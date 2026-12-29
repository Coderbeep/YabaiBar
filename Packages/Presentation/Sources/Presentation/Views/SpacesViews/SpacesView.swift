// Copyright (c) 2025 AeroSpaceBar by Ronen Druker.
// Modifications Copyright (c) 2026 Jakub Kubiak.
// Modified 2026-08-22 by Jakub Kubiak: Filtered workspaces and fullscreen visibility per display.

import AppKit
import Combine
import Domain
import SwiftUI

/// The main spaces view that displays spaces and windows.
///
/// This view provides the primary interface for the AeroSpaceBar application,
/// showing a visual representation of spaces and their associated windows
/// in the menu bar area. It displays the desktop wallpaper as background.
/// This view follows clean architecture principles by only interacting with ViewModels.
struct SpacesView: View {
    /// One-based index of this view's display in `NSScreen.screens`.
    let screenIndex: Int

    /// Core Graphics identifier of the display hosting this panel.
    let displayId: UInt32

    /// Native menu bar height for the display hosting this panel.
    let menuBarHeight: Double

    /// Exact width of the left-half panel on this display.
    let panelWidth: Double

    /// Whether display-specific menu bar sizing is needed for a multi-monitor setup.
    let usesPerDisplayMenuBarLayout: Bool

    /// The spaces ViewModel for managing spaces data and interactions.
    @EnvironmentObject private var viewModel: SpacesViewModel

    /// Mirrors macOS's Accessibility > Display > Reduce transparency setting.
    @Environment(\.accessibilityReduceTransparency) private var accessibilityReduceTransparency

    /// Whether the wallpaper should be visible (faded in).
    @State private var monitoredWallpaperVisibility = false

    /// Whether the wallpaper should be monitored for visibility changes.
    @State private var shouldMonitorWallpaperVisibility = true

    /// Whether the mouse is over the menu-bar-height strip at the top of this display.
    @State private var isMouseHoveringMenuBar = false

    /// Polls the global pointer without installing an invisible hit target over the
    /// native menu bar, keeping File/Edit controls clickable while Quick Hide is active.
    private let mousePositionTimer = Timer.publish(every: 0.1, on: .main, in: .common).autoconnect()

    // MARK: - Computed Properties

    /// Computed property for wallpaper to avoid repeated access
    private var wallpaper: NSImage? {
        viewModel.wallpapersByDisplay[displayId]
    }

    /// Computed property for spaces to avoid repeated access
    private var spaces: [Space] {
        viewModel.spaces.filter(belongsToDisplay)
    }

    /// Display aliases are derived from the complete per-display workspace list,
    /// so hiding an empty workspace does not renumber the workspaces after it.
    private var workspaceDisplayTitles: [String: String] {
        WorkspaceDisplayTitleProvider.titles(
            for: viewModel.allSpaces.filter(belongsToDisplay)
        )
    }

    /// Computed property for window corner radius
    private var cornerRadius: Double {
        viewModel.globalSpacesGeometricProperties.cornerRadius
    }

    /// Adds layout space below the workspace group on thinner displays, moving
    /// the complete group upward without clipping its internal content.
    private var contentBottomPadding: Double {
        guard usesPerDisplayMenuBarLayout else { return 0 }

        return max(0, ConfigurationDefaults.menuBarHeight - menuBarHeight)
    }

    /// Computed property for whether to show window titles
    private var showWindowTitles: Bool {
        viewModel.showWindowTitles
    }

    /// Whether this display's current native macOS Space is confirmed fullscreen.
    private var isFullscreenOnDisplay: Bool {
        viewModel.fullscreenDisplayIDs.contains(displayId)
    }

    /// Whether the view should be hidden based on Quick Hide trigger key + mouse hover combination, menu bar
    /// visibility, or AeroSpace status.
    private var shouldHideView: Bool {
        SpacesBarVisibilityPolicy.shouldHide(
            isFullscreen: isFullscreenOnDisplay,
            isSpacesEnabled: viewModel.isSpacesEnabled,
            isAeroSpaceRunning: viewModel.isAeroSpaceRunning,
            isQuickHideEnabled: viewModel.isQuickHideEnabled,
            isMouseHoveringMenuBar: isMouseHoveringMenuBar,
            isTriggerKeyPressed: viewModel.isQuickHideTriggerKeyPressed
        )
    }

    /// Whether the wallpaper should be visible (faded in)
    private var isWallpaperVisible: Bool {
        wallpaper == nil || !shouldMonitorWallpaperVisibility || monitoredWallpaperVisibility
    }

    /// The body of the spaces view.
    ///
    /// This view creates a horizontal layout of spaces with their associated windows,
    /// using the captured desktop wallpaper as background.
    var body: some View {
        ZStack(alignment: .leading) {
            Group {
                if isFullscreenOnDisplay || accessibilityReduceTransparency {
                    Color(nsColor: .windowBackgroundColor)
                        .brightness(2.0 / 255.0)
                } else if let originalWallpaper = wallpaper {
                    WallpaperBackgroundView(
                        wallpaper: originalWallpaper,
                        width: panelWidth - ConfigurationDefaults.menuBarHorizontalPadding,
                        height: menuBarHeight
                    )
                } else {
                    Color.clear
                }
            }
            .frame(
                width: panelWidth - ConfigurationDefaults.menuBarHorizontalPadding,
                height: menuBarHeight
            )
            .offset(x: ConfigurationDefaults.menuBarHorizontalPadding)

            // Workspace content is independent from wallpaper capture. A delayed or
            // unavailable capture must never make an entire display's bar disappear.
            SpacesContainerView(
                spaces: spaces,
                workspaceDisplayTitles: workspaceDisplayTitles,
                showWindowTitles: showWindowTitles,
                focusWindowOnClick: viewModel.focusWindowOnClick,
                appearanceMode: viewModel.spacesAppearanceMode,
                globalColorProperties: viewModel.globalSpacesColorProperties,
                globalGeometricProperties: viewModel.globalSpacesGeometricProperties,
                globalEffectProperties: viewModel.globalSpacesEffectProperties,
                themeMode: viewModel.themeMode,
                themePresetColorProperties: viewModel.themePresetColorProperties,
                themePresetGeometricProperties: viewModel.themePresetGeometricProperties,
                themePresetEffectProperties: viewModel.themePresetEffectProperties,
                onSwitchToSpace: viewModel.switchToSpace,
                onSwitchToWindow: viewModel.switchToWindow
            )
            .padding(.leading, ConfigurationDefaults.menuBarHorizontalPadding)
            .padding(.bottom, contentBottomPadding)
            .offset(y: (isWallpaperVisible && !shouldHideView) ? 0 : -menuBarHeight)
            .tag("spaces-container")
        }
        // Establish the real panel boundary before corner clipping. The wallpaper
        // begins after the 49-point Apple area, and clipping its intrinsic width
        // first would otherwise expose a 49-point strip at the panel's right edge.
        .frame(width: panelWidth, alignment: .leading)
        .cornerRadius(cornerRadius)
        .opacity((isWallpaperVisible && !shouldHideView) ? 1.0 : 0.0)
        .tag("spaces-wallpaper-group")
        .modifier(
            DisplayMenuBarLayout(
                menuBarHeight: menuBarHeight,
                isEnabled: usesPerDisplayMenuBarLayout
            )
        )
        .tag("spaces-content-zstack")
        .animation(.themeEaseInOutFast, value: shouldMonitorWallpaperVisibility)
        .animation(.themeEaseInOutFast, value: monitoredWallpaperVisibility)
        .animation(.themeEaseInOutFast, value: viewModel.spacesAppearanceMode)
        .animation(.themeEaseInOutFast, value: viewModel.themeMode)
        .animation(.themeEaseInOutFast, value: showWindowTitles)
        .onReceive(mousePositionTimer) { _ in
            viewModel.refreshQuickHideTriggerKeyPressState()
            updateMenuBarHoverState()
        }
        .onChange(of: wallpaper) { oldWallpaper, newWallpaper in
            handleWallpaperChange(
                oldWallpaper: oldWallpaper,
                newWallpaper: newWallpaper,
                spaces: viewModel.spaces
            )
        }
        .onChange(of: viewModel.spaces) { _, newSpaces in
            handleWallpaperChange(
                oldWallpaper: wallpaper,
                newWallpaper: wallpaper,
                spaces: newSpaces
            )
        }
        .onAppear {
            viewModel.refreshQuickHideTriggerKeyPressState()
            updateMenuBarHoverState()
        }
        .tag("spaces-main-view")
    }

    // MARK: - Private Methods

    /// Returns whether a workspace should be represented on this display.
    private func belongsToDisplay(_ space: Space) -> Bool {
        // Named workspaces (for example K and M) act as shared shortcuts and
        // remain available from every display.
        if Int(space.id) == nil {
            return true
        }

        if let workspaceScreenIndex = space.monitorAppKitNSScreenScreensId {
            return workspaceScreenIndex == screenIndex
        }

        return screenIndex == 1
    }

    /// Updates top-edge hover state for this view's display using the global pointer.
    private func updateMenuBarHoverState() {
        guard
            let screen = NSScreen.screens.first(where: { screen in
                (screen.deviceDescription[
                    NSDeviceDescriptionKey("NSScreenNumber")
                ] as? NSNumber)?.uint32Value == displayId
            })
        else {
            isMouseHoveringMenuBar = false
            return
        }

        let screenFrame = screen.frame
        let mouseLocation = NSEvent.mouseLocation
        let isHorizontallyWithinScreen =
            mouseLocation.x >= screenFrame.minX && mouseLocation.x <= screenFrame.maxX
        let isVerticallyWithinMenuBar =
            mouseLocation.y >= screenFrame.maxY - menuBarHeight && mouseLocation.y <= screenFrame.maxY

        // CGRect.contains excludes its maximum edges. Check the bounds explicitly so
        // the physical top edge of the display still reveals the fullscreen bar.
        isMouseHoveringMenuBar = isHorizontallyWithinScreen && isVerticallyWithinMenuBar
    }

    /// Handles wallpaper and spaces changes to manage wallpaper visibility
    private func handleWallpaperChange(
        oldWallpaper: NSImage?,
        newWallpaper: NSImage?,
        spaces: [Space]
    ) {
        if newWallpaper != nil, !spaces.isEmpty {
            // Fade in wallpaper when spaces are available and image is loaded
            if !monitoredWallpaperVisibility {
                monitoredWallpaperVisibility = true
                // Spaces animation only tracks the first time wallpaper is available.
                shouldMonitorWallpaperVisibility = false
            }
            // Fade out and back in when image is loaded and spaces are available
            else if oldWallpaper != newWallpaper, monitoredWallpaperVisibility {
                monitoredWallpaperVisibility = false

                Task { @MainActor in
                    try? await Task.sleep(for: .seconds(0.2))
                    monitoredWallpaperVisibility = true
                }
            }
        }
    }
}

/// Constrains only displays whose native menu bar is thinner than the notched
/// MacBook layout. The built-in display deliberately keeps AeroSpaceBar's
/// original layout and vertical centering.
private struct DisplayMenuBarLayout: ViewModifier {
    let menuBarHeight: Double
    let isEnabled: Bool

    func body(content: Content) -> some View {
        if isEnabled, menuBarHeight < ConfigurationDefaults.menuBarHeight {
            content
                .frame(height: menuBarHeight, alignment: .top)
                .clipped()
                .frame(maxHeight: .infinity, alignment: .top)
        } else {
            content
        }
    }
}

#Preview {
    SpacesView(
        screenIndex: 1,
        displayId: CGMainDisplayID(),
        menuBarHeight: ConfigurationDefaults.menuBarHeight,
        panelWidth: 900,
        usesPerDisplayMenuBarLayout: false
    )
    .environmentObject(DependencyContainer.shared.getSpacesViewModel())
}
