// Copyright (c) 2026 Jakub Kubiak.

import AppKit
import Combine
import Darwin
import Domain
import Foundation

/// Provides native macOS Spaces and window data through yabai.
///
/// Labeled yabai signals wake the repository immediately when Space, display,
/// or window state changes. A slow reconciliation remains as recovery for a
/// yabai restart or a missed event.
@MainActor
public final class YabaiRepository: SpacesGateway {
    private let iconCache: IconCacheProtocol
    private let configurationGateway: ConfigurationGateway
    private let commandExecutor: CommandExecutorProtocol
    /// Each operation takes one snapshot, including after an asynchronous TOML reload.
    private var client: YabaiCLIClient {
        YabaiCLIClient(executablePath: configurationGateway.yabaiPath)
    }

    private var spacesColorProperties: [ColorProperties]
    private var reconciliationTask: Task<Void, Never>?
    private var refreshTask: Task<Void, Never>?
    private var refreshRequested = false
    private var focusRefreshTask: Task<Void, Never>?
    private var focusRefreshGeneration: UInt64 = 0
    private var spaceSignalSource: DispatchSourceSignal?
    private var fullSignalSource: DispatchSourceSignal?
    private var cancellables: Set<AnyCancellable> = []

    private let spacesWithWindowsSubject = CurrentValueSubject<[Space], Never>([])
    private let yabaiRunningSubject = CurrentValueSubject<Bool, Never>(false)

    public var spacesWithWindowsPublisher: AnyPublisher<[Space], Never> {
        spacesWithWindowsSubject.eraseToAnyPublisher()
    }

    /// Whether the latest yabai query succeeded.
    public var yabaiRunningPublisher: AnyPublisher<Bool, Never> {
        yabaiRunningSubject.eraseToAnyPublisher()
    }

    /// Creates the yabai-backed Spaces repository.
    public init(
        iconCache: IconCacheProtocol,
        configurationGateway: ConfigurationGateway,
        commandExecutor: CommandExecutorProtocol = CommandExecutor()
    ) {
        self.iconCache = iconCache
        self.configurationGateway = configurationGateway
        self.commandExecutor = commandExecutor
        spacesColorProperties = configurationGateway.spacesColorPropertiesPublisher.blockingFirst()

        observeAppearanceConfiguration()
        configureSignalSources()
        startEventMonitoring()
    }

    deinit {
        reconciliationTask?.cancel()
        refreshTask?.cancel()
        focusRefreshTask?.cancel()
        spaceSignalSource?.cancel()
        fullSignalSource?.cancel()
    }

    /// Focuses a native Space by its yabai index.
    public func focusSpace(spaceId: String) async throws {
        let client = client
        _ = try await Task.detached(priority: .userInitiated) {
            try client.execute(arguments: ["-m", "space", "--focus", spaceId])
        }.value
        scheduleFocusRefresh()
        scheduleRefresh()
    }

    /// Focuses a window by its macOS window ID.
    public func focusWindow(windowId: String) async throws {
        let client = client
        _ = try await Task.detached(priority: .userInitiated) {
            try client.execute(arguments: ["-m", "window", "--focus", windowId])
        }.value
        scheduleFocusRefresh()
        scheduleRefresh()
    }

    /// Starts yabai's launchd service when it is not already available.
    public func startYabai() async throws {
        try await commandExecutor.run(
            executableURL: URL(fileURLWithPath: client.executablePath),
            arguments: ["--start-service"]
        )
        try await Task.sleep(for: .milliseconds(300))
        scheduleRefresh()
        await reconcileYabaiSignals()
    }

    private func observeAppearanceConfiguration() {
        configurationGateway.spacesColorPropertiesPublisher
            .sink { [weak self] colorProperties in
                guard let self else { return }

                spacesColorProperties = colorProperties
                publish(snapshotSpaces: spacesWithWindowsSubject.value)
            }
            .store(in: &cancellables)
    }

    private func configureSignalSources() {
        signal(SIGUSR1, SIG_IGN)
        signal(SIGUSR2, SIG_IGN)

        let spaceSource = DispatchSource.makeSignalSource(signal: SIGUSR1, queue: .main)
        spaceSource.setEventHandler { [weak self] in
            MainActor.assumeIsolated {
                self?.scheduleFocusRefresh()
                self?.scheduleRefresh()
            }
        }
        spaceSource.resume()
        spaceSignalSource = spaceSource

        let fullSource = DispatchSource.makeSignalSource(signal: SIGUSR2, queue: .main)
        fullSource.setEventHandler { [weak self] in
            MainActor.assumeIsolated {
                self?.scheduleRefresh()
            }
        }
        fullSource.resume()
        fullSignalSource = fullSource

        NSWorkspace.shared
            .notificationCenter
            .publisher(for: NSWorkspace.activeSpaceDidChangeNotification)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                MainActor.assumeIsolated {
                    self?.scheduleFocusRefresh()
                    self?.scheduleRefresh()
                }
            }
            .store(in: &cancellables)
    }

    private func startEventMonitoring() {
        reconciliationTask?.cancel()
        reconciliationTask = Task { @MainActor [weak self] in
            self?.scheduleRefresh()
            await self?.reconcileYabaiSignals()

            while !Task.isCancelled {
                do {
                    try await Task.sleep(for: .seconds(10))
                } catch {
                    return
                }
                self?.scheduleRefresh()
                await self?.reconcileYabaiSignals()
            }
        }
    }

    /// Keeps focus queries independent of slower full snapshot reconciliation.
    /// A newer notification supersedes any older in-flight focus query.
    private func scheduleFocusRefresh() {
        focusRefreshGeneration &+= 1
        let generation = focusRefreshGeneration
        focusRefreshTask?.cancel()
        focusRefreshTask = Task { @MainActor [weak self] in
            await self?.refreshSpaceFocus(generation: generation)
            if self?.focusRefreshGeneration == generation {
                self?.focusRefreshTask = nil
            }
        }
    }

    /// Coalesces structural yabai events into one serialized snapshot stream.
    /// An event received during a query requests another pass instead of
    /// letting a stale query overwrite the latest state.
    private func scheduleRefresh() {
        refreshRequested = true
        guard refreshTask == nil else { return }

        refreshTask = Task { @MainActor [weak self] in
            do {
                try await Task.sleep(for: .milliseconds(15))
            } catch {
                return
            }

            while let self, refreshRequested, !Task.isCancelled {
                refreshRequested = false
                await refreshSnapshot()
            }
            self?.refreshTask = nil
        }
    }

    /// Updates the selected Space without waiting for window and display queries.
    /// The full snapshot still follows to reconcile structural changes.
    private func refreshSpaceFocus(generation: UInt64) async {
        guard !spacesWithWindowsSubject.value.isEmpty else { return }

        let client = client

        do {
            let spaceData = try await Task.detached(priority: .userInitiated) {
                try client.execute(arguments: ["-m", "query", "--spaces"])
            }.value
            let queriedSpaces = try JSONDecoder().decode([YabaiSpaceDTO].self, from: spaceData)
            guard !Task.isCancelled, generation == focusRefreshGeneration else { return }

            let spaces = YabaiSpaceFocus.applying(queriedSpaces, to: spacesWithWindowsSubject.value)
            if spaces != spacesWithWindowsSubject.value {
                spacesWithWindowsSubject.send(spaces)
            }
        } catch {
            // A full snapshot follows and reports yabai failures if needed.
        }
    }

    private func reconcileYabaiSignals() async {
        let client = client
        let processId = ProcessInfo.processInfo.processIdentifier
        let registrations = YabaiSignalRegistration.all

        do {
            try await Task.detached(priority: .utility) {
                let data = try client.execute(arguments: ["-m", "signal", "--list"])
                let installedSignals = try JSONDecoder().decode([YabaiInstalledSignal].self, from: data)

                for registration in registrations where !installedSignals.contains(where: { signal in
                    signal.label == registration.label &&
                        signal.event == registration.event &&
                        signal.action == registration.action(processId: processId)
                }) {
                    _ = try? client.execute(arguments: registration.removeArguments)
                    _ = try client.execute(arguments: registration.addArguments(processId: processId))
                }
            }.value
        } catch {
            Logger.warning(
                "Failed to register YabaiBar event signals",
                category: Logger.spaces,
                metadata: ["error": error.localizedDescription]
            )
        }
    }

    private func refreshSnapshot() async {
        let client = client

        do {
            let snapshot = try await Task.detached(priority: .utility) {
                let displaysData = try client.execute(arguments: ["-m", "query", "--displays"])
                let spacesData = try client.execute(arguments: ["-m", "query", "--spaces"])
                let windowsData = try client.execute(arguments: ["-m", "query", "--windows"])

                let decoder = JSONDecoder()
                return try YabaiSnapshot(
                    displays: decoder.decode([YabaiDisplayDTO].self, from: displaysData),
                    spaces: decoder.decode([YabaiSpaceDTO].self, from: spacesData),
                    windows: decoder.decode([YabaiWindowDTO].self, from: windowsData)
                )
            }.value

            guard !Task.isCancelled else { return }

            if refreshRequested {
                return
            }

            publish(snapshotSpaces: snapshot.domainSpaces(screenIndicesByDisplayUUID: screenIndicesByDisplayUUID()))
            if !yabaiRunningSubject.value {
                yabaiRunningSubject.send(true)
            }
        } catch {
            if yabaiRunningSubject.value {
                yabaiRunningSubject.send(false)
            }
            Logger.warning(
                "Failed to refresh yabai Spaces",
                category: Logger.spaces,
                metadata: ["error": error.localizedDescription]
            )
        }
    }

    private func screenIndicesByDisplayUUID() -> [String: Int] {
        Dictionary(uniqueKeysWithValues: NSScreen.screens.enumerated().compactMap { index, screen in
            guard
                let displayId = (screen.deviceDescription[
                    NSDeviceDescriptionKey("NSScreenNumber")
                ] as? NSNumber)?.uint32Value,
                let uuid = unsafe CGDisplayCreateUUIDFromDisplayID(displayId)?.takeRetainedValue(),
                let identifier = CFUUIDCreateString(nil, uuid) as String?
            else {
                return nil
            }

            return (identifier.uppercased(), index + 1)
        })
    }

    private func publish(snapshotSpaces: [Space]) {
        var spaces = snapshotSpaces

        spaces.indices.forEach { spaceIndex in
            if spaceIndex < spacesColorProperties.count {
                spaces[spaceIndex].colorProperties = spacesColorProperties[spaceIndex]
            }

            spaces[spaceIndex].windows.indices.forEach { windowIndex in
                guard let appName = spaces[spaceIndex].windows[windowIndex].appName else { return }

                spaces[spaceIndex].windows[windowIndex].appIcon = iconCache.icon(for: appName)
            }
        }

        if spaces != spacesWithWindowsSubject.value {
            spacesWithWindowsSubject.send(spaces)
        }
    }
}
