// Copyright (c) 2025 AeroSpaceBar by Ronen Druker.
// Modifications Copyright (c) 2026 Jakub Kubiak.
// Modified 2026-08-22 by Jakub Kubiak: Added per-display workspace panels and fullscreen visibility.

import Domain
import SwiftUI

/// The application delegate that manages the menu bar panel and application lifecycle.
///
/// This delegate is responsible for:
/// - Setting up and managing the menu bar panel
/// - Handling screen parameter changes
/// - Managing menu items (Settings, Quit)
/// - Coordinating with the main app ViewModel
/// - Managing the application's lifecycle events
@MainActor
public final class AppDelegate: NSObject, NSApplicationDelegate, NSWindowDelegate {
    /// Menu bar panels displaying the spaces interface, one per macOS display.
    private var spacesPanels: [NSPanel] = []

    /// The groups panel that displays the groups interface.
    private var groupsPanel: NSPanel?

    /// The foreground overlay panel that draws colored rectangles above system menu bar icons.
    private var groupsForegroundOverlayPanel: NSPanel?

    /// The About window instance to prevent multiple windows.
    private var aboutWindow: NSPanel?

    /// The spaces ViewModel for managing spaces data and interactions.
    private var spacesViewModel: SpacesViewModel?

    /// The groups ViewModel for managing groups data and interactions.
    private var groupsViewModel: GroupsViewModel?

    /// The dependency container for accessing services.
    private let dependencyContainer = DependencyContainer.shared

    /// Called when the application has finished launching.
    ///
    /// This method initializes the main app ViewModel, sets up the menu bar panel,
    /// and registers for screen parameter change notifications.
    /// - Parameter notification: The launch notification
    public func applicationDidFinishLaunching(_: Notification) {
        Logger.info("Application launching", category: Logger.app, metadata: [
            "version": Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "unknown",
            "build": Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "unknown"
        ])

        // Initialize the ViewModels and setup panels
        Task { @MainActor in
            Logger.beginInterval("App Initialization", id: Logger.SignpostID.spacesFetch)

            initializeAllPanels()

            Logger.endInterval("App Initialization", id: Logger.SignpostID.spacesFetch)
            Logger.info("Application launch completed", category: Logger.app)
        }

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(screenParametersDidChange(_:)),
            name: NSApplication.didChangeScreenParametersNotification,
            object: nil
        )

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(showAboutWindowNotification(_:)),
            name: .showAboutWindow,
            object: nil
        )

        Logger.info("Screen parameter change observer registered", category: Logger.app)
    }

    /// Handles screen parameter changes by updating the menu bar panel.
    ///
    /// This method is called when the screen configuration changes (e.g., display connected/disconnected,
    /// resolution changes, etc.) and ensures the menu bar panel is properly positioned and sized.
    /// - Parameter notification: The screen parameters change notification
    @objc
    private func screenParametersDidChange(_: Notification) {
        Logger.info("Screen parameters changed", category: Logger.app, metadata: [
            "screenCount": NSScreen.screens.count,
            "mainScreenFrame": NSScreen.main?.frame.debugDescription ?? "unknown"
        ])

        initializeAllPanels()
    }

    /// Initializes all panels (Release builds or fallback)
    @MainActor
    private func initializeAllPanels() {
        guard let screenFrame = NSScreen.main?.frame else { return }

        spacesViewModel = dependencyContainer.getSpacesViewModel()
        Logger.info("SpacesViewModel initialized", category: Logger.app)

        groupsViewModel = dependencyContainer.getGroupsViewModel()
        Logger.info("GroupsViewModel initialized", category: Logger.app)

        setupSpacesPanels()
        setupGroupsPanel(screenFrame: screenFrame)
        setupGroupsForegroundOverlayPanel(screenFrame: screenFrame)
    }

    /// Configures and displays one workspace menu bar panel per macOS display.
    ///
    /// Each hosted view uses a one-based `NSScreen.screens` index to render only
    /// the yabai Spaces attached to that display.
    @MainActor
    private func setupSpacesPanels() {
        guard let spacesViewModel else {
            Logger.warning("SpacesViewModel not initialized yet", category: Logger.app)
            return
        }

        let menuBarHeightsByDisplay = detectSystemMenuBarHeightsByDisplay()
        let usesPerDisplayMenuBarLayout = NSScreen.screens.count > 1

        spacesPanels.forEach { panel in
            panel.orderOut(nil)
            panel.close()
        }

        spacesPanels = NSScreen.screens.enumerated().compactMap { index, screen in
            let screenFrame = screen.frame
            let displayId = (screen.deviceDescription[
                NSDeviceDescriptionKey("NSScreenNumber")
            ] as? NSNumber)?.uint32Value ?? CGMainDisplayID()
            let menuBarHeight = menuBarHeightsByDisplay[displayId] ?? fallbackMenuBarHeight(
                for: screen,
                mainMenuBarHeight: spacesViewModel.menuBarHeight
            )
            let spacesFrame = NSRect(
                x: screenFrame.origin.x,
                y: screenFrame.origin.y,
                width: screenFrame.width / 2,
                height: screenFrame.height
            )

            let spacesView = SpacesView(
                screenIndex: index + 1,
                displayId: displayId,
                menuBarHeight: menuBarHeight,
                panelWidth: spacesFrame.width,
                usesPerDisplayMenuBarLayout: usesPerDisplayMenuBarLayout
            )
            .environmentObject(spacesViewModel)

            var panel: NSPanel?
            setupPanel(
                &panel,
                frame: spacesFrame,
                level: Int(CGWindowLevelForKey(.statusWindow)),
                hostingRootView: AnyView(spacesView)
            )
            return panel
        }

        Logger.info("Spaces panels initialized", category: Logger.app, metadata: [
            "panelCount": spacesPanels.count,
            "menuBarHeightsByDisplay": menuBarHeightsByDisplay
                .sorted(by: { $0.key < $1.key })
                .map { "\($0.key):\($0.value)" }
                .joined(separator: ",")
        ])
    }

    /// Reads the WindowServer menu bar window for each connected display. Unlike
    /// the global menu bar height, these frames preserve the thinner geometry used
    /// by external displays when the built-in display has a notch.
    private func detectSystemMenuBarHeightsByDisplay() -> [UInt32: Double] {
        guard
            let windowInfo = CGWindowListCopyWindowInfo(
                [.optionOnScreenOnly, .excludeDesktopElements],
                kCGNullWindowID
            ) as? [[String: Any]]
        else {
            return [:]
        }

        let menuBarFrames = windowInfo.compactMap { info -> CGRect? in
            guard
                info[kCGWindowOwnerName as String] as? String == "Window Server",
                info[kCGWindowName as String] as? String == "Menubar",
                (info[kCGWindowLayer as String] as? NSNumber)?.int32Value == kCGMainMenuWindowLevel,
                let bounds = info[kCGWindowBounds as String] as? NSDictionary
            else {
                return nil
            }

            return CGRect(dictionaryRepresentation: bounds)
        }

        return Dictionary(uniqueKeysWithValues: NSScreen.screens.compactMap { screen -> (UInt32, Double)? in
            guard
                let screenNumber = screen.deviceDescription[
                    NSDeviceDescriptionKey("NSScreenNumber")
                ] as? NSNumber
            else {
                return nil
            }

            let displayId = screenNumber.uint32Value
            let displayBounds = CGDisplayBounds(displayId)
            guard
                let menuBarFrame = menuBarFrames.first(where: { frame in
                    displayBounds.contains(CGPoint(x: frame.midX, y: frame.midY))
                })
            else {
                return nil
            }

            return (displayId, Double(menuBarFrame.height))
        })
    }

    /// Provides stable geometry if the system menu bar window is temporarily absent,
    /// for example while the application launches over a fullscreen Space.
    private func fallbackMenuBarHeight(for screen: NSScreen, mainMenuBarHeight: Double) -> Double {
        if screen.safeAreaInsets.top > 0 {
            return max(mainMenuBarHeight, Double(screen.safeAreaInsets.top))
        }

        return min(mainMenuBarHeight, 30)
    }

    /// Configures and displays the groups panel.
    ///
    /// This method creates or updates the groups panel with the correct dimensions
    /// and content. The panel spans half the screen width and the full screen height,
    /// positioned on the right side of the screen.
    /// - Parameter screenFrame: The frame of the main screen.
    @MainActor
    private func setupGroupsPanel(screenFrame: CGRect) {
        // System Menu Bar applications origin position is relative the to full screen size,
        // so we need to set the groups panel to cover the full screen width.
        let groupsFrame = NSRect(
            x: screenFrame.origin.x,
            y: screenFrame.origin.y,
            width: screenFrame.width,
            height: screenFrame.height
        )

        guard let groupsViewModel else {
            Logger.warning("GroupsViewModel not initialized yet", category: Logger.app)
            return
        }

        let groupsView = GroupsView()
            .environmentObject(groupsViewModel)

        setupPanel(
            &groupsPanel,
            frame: groupsFrame,
            level: Int(CGWindowLevelForKey(.utilityWindow)),
            hostingRootView: AnyView(groupsView),
            ignoresMouseEvents: true
        )
    }

    /// Configures and displays the groups foreground overlay panel.
    ///
    /// This panel draws semi-transparent foreground color rectangles above the system menu bar icons.
    /// It sits at `statusWindow` level (above system menu bar icons) and ignores mouse events
    /// so clicks pass through to the actual menu bar icons underneath. The panel only covers the
    /// right half of the screen (where groups reside) to avoid interfering with the system menu
    /// bar event handling on the left side where the spaces panel operates.
    /// - Parameter screenFrame: The frame of the main screen.
    @MainActor
    private func setupGroupsForegroundOverlayPanel(screenFrame: CGRect) {
        let overlayFrame = NSRect(
            x: screenFrame.origin.x,
            y: screenFrame.origin.y,
            width: screenFrame.width,
            height: screenFrame.height
        )

        guard let groupsViewModel else {
            Logger.warning("GroupsViewModel not initialized yet for foreground overlay", category: Logger.app)
            return
        }

        let overlayView = GroupsForegroundOverlayHostView()
            .environmentObject(groupsViewModel)

        setupPanel(
            &groupsForegroundOverlayPanel,
            frame: overlayFrame,
            level: Int(CGWindowLevelForKey(.statusWindow)),
            hostingRootView: AnyView(overlayView),
            ignoresMouseEvents: true
        )
    }

    /// Sets up an NSPanel with the provided parameters.
    ///
    /// This method creates or updates an NSPanel with the specified frame, window level,
    /// and SwiftUI content. The panel is configured to be non-activating and join all spaces.
    /// - Parameters:
    ///   - panel: A reference to the panel to set up or update
    ///   - frame: The frame for the panel
    ///   - level: The window level for the panel
    ///   - hostingRootView: The SwiftUI view to host in the panel
    ///   - ignoresMouseEvents: Whether the panel should ignore mouse events (default: false)
    private func setupPanel(
        _ panel: inout NSPanel?,
        frame: CGRect,
        level: Int,
        hostingRootView: AnyView,
        ignoresMouseEvents: Bool = false
    ) {
        if let existingPanel = panel {
            existingPanel.setFrame(frame, display: true)
            return
        }

        let newPanel = NSPanel(
            contentRect: frame,
            styleMask: [.nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        newPanel.level = NSWindow.Level(rawValue: level)
        newPanel.backgroundColor = .clear
        newPanel.hasShadow = false
        if ignoresMouseEvents {
            newPanel.ignoresMouseEvents = true
        }
        newPanel.collectionBehavior = [.canJoinAllSpaces]
        let hostingView = NSHostingView(rootView: hostingRootView)
        hostingView.frame = NSRect(origin: .zero, size: frame.size)
        hostingView.autoresizingMask = [.width, .height]
        newPanel.contentView = hostingView
        // SwiftUI's intrinsic content size must not shrink a per-display panel.
        newPanel.setFrame(frame, display: true)
        newPanel.orderFront(nil)
        panel = newPanel
    }

    /// Handles the show about window notification.
    @objc
    private func showAboutWindowNotification(_: Notification) {
        showAboutWindow()
    }

    /// Shows the About window.
    @objc
    private func showAboutWindow() {
        // If the About window already exists, just focus it
        if let existingWindow = aboutWindow, existingWindow.isVisible {
            existingWindow.makeKeyAndOrderFront(nil)
            NSApp.activate(ignoringOtherApps: true)
            return
        }

        let panel = NSPanel(
            contentRect: NSRect(x: 0, y: 0, width: 450, height: 450),
            styleMask: [.titled, .closable, .nonactivatingPanel],
            backing: .buffered,
            defer: true
        )

        panel.title = "About YabaiBar"
        panel.center()

        // Make panel always on top
        panel.level = .floating
        panel.hidesOnDeactivate = false

        // This is crucial for floating panels over full-screen apps
        panel.collectionBehavior.insert(.fullScreenAuxiliary)

        // Set up panel delegate to clean up reference when closed
        panel.delegate = self

        let aboutView = AboutView()
        panel.contentView = NSHostingView(rootView: aboutView)

        // Store reference to prevent multiple windows
        aboutWindow = panel

        panel.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    // MARK: - NSWindowDelegate

    /// Called when the About window is closed to clean up the reference.
    public func windowWillClose(_ notification: Notification) {
        guard let panel = notification.object as? NSPanel else { return }

        // Clean up if this is our About window
        if panel === aboutWindow {
            // Clear the delegate to prevent any further callbacks
            panel.delegate = nil
            // Clear our reference
            aboutWindow = nil
        }
    }
}
