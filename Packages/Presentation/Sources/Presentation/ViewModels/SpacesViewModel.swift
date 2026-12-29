// Copyright (c) 2025 AeroSpaceBar by Ronen Druker.
// Modifications Copyright (c) 2026 Jakub Kubiak.
// Modified 2026-08-22 by Jakub Kubiak: Exposed per-display fullscreen visibility.

import AppKit
import Combine
import Domain
import SwiftUI

/// ViewModel for managing spaces data and interactions.
///
/// This ViewModel manages the state of spaces data, including fetching,
/// updating, and providing user interactions for spaces and windows.
/// It runs on the main actor and uses Combine for reactive updates.
@MainActor
public final class SpacesViewModel: ObservableObject {
    /// Whether yabai is currently running on the system.
    @Published var isYabaiRunning: Bool

    /// Current desktop wallpaper strips keyed by `CGDirectDisplayID`.
    @Published var wallpapersByDisplay: [UInt32: NSImage]

    /// The list of all available spaces with their associated windows (including empty spaces).
    @Published var allSpaces: [Space]

    /// The list of available spaces with their associated windows (filtered based on showEmptySpaces setting).
    @Published var spaces: [Space]

    /// UI configuration properties.
    @Published var spacesAppearanceMode: SpacesAppearanceMode {
        didSet {
            Task { [self] in
                await configurationGateway.setSpacesAppearanceMode(spacesAppearanceMode)
            }
        }
    }

    @Published var menuBarHeight: Double
    @Published var showWindowTitles: Bool {
        didSet {
            Task { [self] in
                await configurationGateway.setShowWindowTitles(showWindowTitles)
            }
        }
    }

    @Published var focusWindowOnClick: Bool {
        didSet {
            Task { [self] in
                await configurationGateway.setFocusWindowOnClick(focusWindowOnClick)
            }
        }
    }

    @Published var showEmptySpaces: Bool {
        didSet {
            Task { [self] in
                await configurationGateway.setShowEmptySpaces(showEmptySpaces)
            }
        }
    }

    /// The set of space IDs that are hidden from the menu bar interface.
    @Published var hiddenSpaces: Set<String> {
        didSet {
            Task { [self] in
                await configurationGateway.setHiddenSpaces(Array(hiddenSpaces))
            }
        }
    }

    /// Whether to show the Apple Button as a space background.
    @Published var showAppleButtonAsSpace: Bool {
        didSet {
            Task { [self] in
                await configurationGateway.setShowAppleButtonAsSpace(showAppleButtonAsSpace)
            }
        }
    }

    /// The color properties for the Apple Button space element.
    @Published var appleButtonColorProperties: ColorProperties {
        didSet {
            Task { [self] in
                await configurationGateway.setAppleButtonColorProperties(appleButtonColorProperties)
            }
        }
    }

    /// The geometric properties for the Apple Button space element.
    @Published var appleButtonGeometricProperties: GeometricProperties {
        didSet {
            Task { [self] in
                await configurationGateway.setAppleButtonGeometricProperties(appleButtonGeometricProperties)
            }
        }
    }

    /// The effect properties for the Apple Button space element.
    @Published var appleButtonEffectProperties: EffectProperties {
        didSet {
            Task { [self] in
                await configurationGateway.setAppleButtonEffectProperties(appleButtonEffectProperties)
            }
        }
    }

    @Published var globalSpacesColorProperties: ColorProperties {
        didSet {
            Task { [self] in
                await configurationGateway.setGlobalSpacesColorProperties(globalSpacesColorProperties)
            }
        }
    }

    /// Global geometric properties for spaces.
    @Published var globalSpacesGeometricProperties: GeometricProperties {
        didSet {
            Task { [self] in
                await configurationGateway.setGlobalSpacesGeometricProperties(globalSpacesGeometricProperties)
            }
        }
    }

    /// Global effect properties for spaces.
    @Published var globalSpacesEffectProperties: EffectProperties {
        didSet {
            Task { [self] in
                await configurationGateway.setGlobalSpacesEffectProperties(globalSpacesEffectProperties)
            }
        }
    }

    /// Whether the Quick Hide trigger key is currently being held.
    @Published var isQuickHideTriggerKeyPressed: Bool = false

    /// Whether the Quick Hide feature is enabled.
    @Published var isQuickHideEnabled: Bool

    /// Whether the system menu bar is currently visible.
    @Published var isMenuBarVisible: Bool

    /// YabaiBar visibility keyed by `CGDirectDisplayID`.
    @Published var menuBarVisibilityByDisplay: [UInt32: Bool]

    /// Display IDs whose current native macOS Space is confirmed fullscreen.
    @Published var fullscreenDisplayIDs: Set<UInt32>

    /// Whether spaces functionality is enabled via feature flags.
    @Published var isSpacesEnabled: Bool

    /// The current theme mode.
    @Published var themeMode: ThemeMode

    /// The current theme preset.
    @Published var themePresetColorProperties: ThemePresetColorProperties

    /// The current theme preset geometric properties.
    @Published var themePresetGeometricProperties: GeometricProperties {
        didSet {
            Task { [self] in
                await configurationGateway.setThemePresetGeometricProperties(themePresetGeometricProperties)
            }
        }
    }

    /// The current theme preset effect properties.
    @Published var themePresetEffectProperties: EffectProperties {
        didSet {
            Task { [self] in
                await configurationGateway.setThemePresetEffectProperties(themePresetEffectProperties)
            }
        }
    }

    private let spacesGateway: SpacesGateway
    private let configurationGateway: ConfigurationGateway
    private let systemMenuBarGateway: SystemMenuBarGateway
    private let keyboardShortcutsGateway: KeyboardShortcutsGateway
    private let featureFlagsGateway: FeatureFlagsGateway

    /// Cancellable subscriptions for Combine publishers.
    private var cancellables: Set<AnyCancellable> = []

    init(
        spacesGateway: SpacesGateway,
        configurationGateway: ConfigurationGateway,
        systemMenuBarGateway: SystemMenuBarGateway,
        keyboardShortcutsGateway: KeyboardShortcutsGateway,
        featureFlagsGateway: FeatureFlagsGateway
    ) {
        self.spacesGateway = spacesGateway
        self.configurationGateway = configurationGateway
        self.systemMenuBarGateway = systemMenuBarGateway
        self.keyboardShortcutsGateway = keyboardShortcutsGateway
        self.featureFlagsGateway = featureFlagsGateway

        // Load initial values from the current gateway state
        isYabaiRunning = spacesGateway.yabaiRunningPublisher.blockingFirst()
        wallpapersByDisplay = systemMenuBarGateway.wallpaperPublisher.blockingFirst()

        allSpaces = spacesGateway.spacesWithWindowsPublisher.blockingFirst()
        spaces = []

        menuBarHeight = systemMenuBarGateway.menuBarHeightPublisher.blockingFirst()
        showWindowTitles = configurationGateway.showWindowTitlesPublisher.blockingFirst()
        focusWindowOnClick = configurationGateway.focusWindowOnClickPublisher.blockingFirst()
        showEmptySpaces = configurationGateway.showEmptySpacesPublisher.blockingFirst()
        hiddenSpaces = Set(configurationGateway.hiddenSpacesPublisher.blockingFirst())
        isMenuBarVisible = systemMenuBarGateway.menuBarVisibilityPublisher.blockingFirst()
        menuBarVisibilityByDisplay = systemMenuBarGateway.menuBarVisibilityByDisplayPublisher.blockingFirst()
        fullscreenDisplayIDs = systemMenuBarGateway.fullscreenDisplayIDsPublisher.blockingFirst()
        isSpacesEnabled = featureFlagsGateway.featureFlagsPublisher.blockingFirst().enableSpaces
        spacesAppearanceMode = configurationGateway.spacesAppearanceModePublisher.blockingFirst()
        globalSpacesColorProperties = configurationGateway.globalSpacesColorPropertiesPublisher.blockingFirst()
        globalSpacesGeometricProperties = configurationGateway.globalSpacesGeometricPropertiesPublisher.blockingFirst()
        globalSpacesEffectProperties = configurationGateway.globalSpacesEffectPropertiesPublisher.blockingFirst()
        themeMode = configurationGateway.themeModePublisher.blockingFirst()
        themePresetColorProperties = configurationGateway.themePresetColorPropertiesPublisher.blockingFirst()
        themePresetGeometricProperties = configurationGateway.themePresetGeometricPropertiesPublisher.blockingFirst()
        themePresetEffectProperties = configurationGateway.themePresetEffectPropertiesPublisher.blockingFirst()
        showAppleButtonAsSpace = configurationGateway.showAppleButtonAsSpacePublisher.blockingFirst()
        appleButtonColorProperties = configurationGateway.appleButtonColorPropertiesPublisher.blockingFirst()
        appleButtonGeometricProperties = configurationGateway.appleButtonGeometricPropertiesPublisher.blockingFirst()
        appleButtonEffectProperties = configurationGateway.appleButtonEffectPropertiesPublisher.blockingFirst()
        isQuickHideEnabled = configurationGateway.quickHideEnabledPublisher.blockingFirst()

        updateFilteredSpaces()
        setupReactiveSubscriptions()

        Task {
            guard !isYabaiRunning else { return }

            do {
                try await spacesGateway.startYabai()
            } catch {
                Logger.error("Failed to start yabai", error: error, category: Logger.spaces)
            }
        }
    }

    // MARK: - Public Methods

    /// Reconciles modifier state in case macOS dropped an event during a Space transition.
    func refreshQuickHideTriggerKeyPressState() {
        keyboardShortcutsGateway.refreshQuickHideTriggerKeyPressState()
    }

    /// Focuses a native Space by its yabai index.
    func switchToSpace(_ space: Space) {
        guard isSpacesEnabled else { return }

        Task {
            do {
                try await spacesGateway.focusSpace(spaceId: space.id)
            } catch {
                Logger.error("Error focusing space", error: error, category: Logger.spaces)
            }
        }
    }

    /// Focuses the selected window through yabai.
    func switchToWindow(_ window: Domain.Window) {
        guard isSpacesEnabled else { return }

        Task {
            do {
                try await spacesGateway.focusWindow(windowId: String(window.id))
            } catch {
                Logger.error("Error focusing window", error: error, category: Logger.spaces)
            }
        }
    }

    /// Sets up reactive bindings for state changes.
    ///
    /// This method establishes Combine subscriptions to monitor changes
    /// in UI configuration and wallpaper, responding accordingly.
    private func setupReactiveSubscriptions() {
        // Monitor yabai running status changes
        spacesGateway.yabaiRunningPublisher
            .assign(to: &$isYabaiRunning)

        // Monitor wallpaper changes
        systemMenuBarGateway.wallpaperPublisher
            .assign(to: &$wallpapersByDisplay)

        // Monitor spaces changes
        spacesGateway.spacesWithWindowsPublisher
            .sink { [weak self] allSpacesData in
                let sortedAllSpaces = allSpacesData.sorted {
                    (Int($0.id) ?? .max) < (Int($1.id) ?? .max)
                }
                self?.allSpaces = sortedAllSpaces

                // Update filtered spaces based on showEmptySpaces setting
                self?.updateFilteredSpaces()
            }
            .store(in: &cancellables)

        // Monitor UI configuration changes
        systemMenuBarGateway.menuBarHeightPublisher
            .assign(to: &$menuBarHeight)

        configurationGateway.showWindowTitlesPublisher
            .assign(to: &$showWindowTitles)

        configurationGateway.focusWindowOnClickPublisher
            .assign(to: &$focusWindowOnClick)

        configurationGateway.showEmptySpacesPublisher
            .sink { [weak self] showEmpty in
                self?.showEmptySpaces = showEmpty
                self?.updateFilteredSpaces()
            }
            .store(in: &cancellables)

        configurationGateway.hiddenSpacesPublisher
            .sink { [weak self] hidden in
                self?.hiddenSpaces = Set(hidden)
                self?.updateFilteredSpaces()
            }
            .store(in: &cancellables)

        // Monitor system menu bar visibility changes
        systemMenuBarGateway.menuBarVisibilityPublisher
            .assign(to: &$isMenuBarVisible)

        systemMenuBarGateway.menuBarVisibilityByDisplayPublisher
            .assign(to: &$menuBarVisibilityByDisplay)

        systemMenuBarGateway.fullscreenDisplayIDsPublisher
            .assign(to: &$fullscreenDisplayIDs)

        // Subscribe to feature flags changes
        featureFlagsGateway.featureFlagsPublisher
            .sink { [weak self] featureFlags in
                if self?.isSpacesEnabled != featureFlags.enableSpaces {
                    self?.isSpacesEnabled = featureFlags.enableSpaces
                }
            }
            .store(in: &cancellables)

        configurationGateway.spacesAppearanceModePublisher
            .assign(to: &$spacesAppearanceMode)

        configurationGateway.globalSpacesColorPropertiesPublisher
            .assign(to: &$globalSpacesColorProperties)

        configurationGateway.globalSpacesGeometricPropertiesPublisher
            .assign(to: &$globalSpacesGeometricProperties)

        configurationGateway.globalSpacesEffectPropertiesPublisher
            .assign(to: &$globalSpacesEffectProperties)

        configurationGateway.themeModePublisher
            .assign(to: &$themeMode)

        configurationGateway.themePresetColorPropertiesPublisher
            .assign(to: &$themePresetColorProperties)

        configurationGateway.themePresetGeometricPropertiesPublisher
            .assign(to: &$themePresetGeometricProperties)

        configurationGateway.themePresetEffectPropertiesPublisher
            .assign(to: &$themePresetEffectProperties)

        keyboardShortcutsGateway.quickHideTriggerKeyPressStatePublisher
            .assign(to: &$isQuickHideTriggerKeyPressed)

        configurationGateway.quickHideEnabledPublisher
            .assign(to: &$isQuickHideEnabled)

        configurationGateway.showAppleButtonAsSpacePublisher
            .assign(to: &$showAppleButtonAsSpace)

        configurationGateway.appleButtonColorPropertiesPublisher
            .assign(to: &$appleButtonColorProperties)

        configurationGateway.appleButtonGeometricPropertiesPublisher
            .assign(to: &$appleButtonGeometricProperties)

        configurationGateway.appleButtonEffectPropertiesPublisher
            .assign(to: &$appleButtonEffectProperties)
    }

    private func updateFilteredSpaces() {
        spaces = allSpaces.filter { space in
            // Always exclude hidden spaces
            guard !hiddenSpaces.contains(space.id) else { return false }

            // Apply showEmptySpaces filter
            return showEmptySpaces || !space.windows.isEmpty || space.isFocused || space.isVisible
        }
    }
}
