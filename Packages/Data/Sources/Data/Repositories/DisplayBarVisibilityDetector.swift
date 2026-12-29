// Copyright (c) 2026 Jakub Kubiak.

import CoreGraphics
import Foundation

/// A display participating in menu bar visibility detection.
internal struct DisplayVisibilitySnapshot: Equatable {
    internal let id: UInt32
    internal let bounds: CGRect
}

/// The subset of window metadata needed to determine whether a display's bar should be visible.
internal struct DisplayWindowSnapshot: Equatable {
    internal let frame: CGRect
    internal let title: String?
    internal let layer: Int
    internal let ownerName: String?
    internal let ownerBundleIdentifier: String?
    internal let ownerApplicationCategory: String?
    internal let accessibilitySubrole: String?
    internal let accessibilityFullscreen: Bool?
    internal let isOnScreen: Bool
}

/// Computes AeroSpaceBar visibility independently for each connected display.
internal enum DisplayBarVisibilityDetector {
    /// A small tolerance for fullscreen windows whose reported bounds differ by a pixel.
    private static let fullscreenBoundsTolerance: CGFloat = 2

    /// System UI processes can expose transparent full-display support windows.
    /// These are overlays, not fullscreen applications.
    private static let excludedFullscreenOwnerBundleIdentifiers: Set<String> = [
        "com.apple.notificationcenterui"
    ]

    /// Returns whether AeroSpaceBar should be visible for every display ID.
    ///
    /// A display's bar is visible only when its system menu bar window exists and no
    /// application window covers the complete display. Checking the covering window
    /// directly keeps the bar hidden even while macOS temporarily reveals its menu bar
    /// over a fullscreen application.
    internal static func visibilityByDisplay(
        displays: [DisplayVisibilitySnapshot],
        windows: [DisplayWindowSnapshot],
        fullscreenDisplayIDs: Set<UInt32> = []
    ) -> [UInt32: Bool] {
        let coveringApplicationDisplayIDs = fullscreenApplicationDisplayIDs(
            displays: displays,
            windows: windows
        )

        return Dictionary(uniqueKeysWithValues: displays.map { display in
            let hasSystemMenuBar = windows.contains { window in
                isSystemMenuBar(window, on: display)
            }
            let hasFullscreenApplication = fullscreenDisplayIDs.contains(display.id) ||
                coveringApplicationDisplayIDs.contains(display.id)

            return (display.id, hasSystemMenuBar && !hasFullscreenApplication)
        })
    }

    /// Returns display IDs covered by a normal application window, including
    /// borderless and exclusive game fullscreen modes that remain on a type-0 Space.
    internal static func fullscreenApplicationDisplayIDs(
        displays: [DisplayVisibilitySnapshot],
        windows: [DisplayWindowSnapshot]
    ) -> Set<UInt32> {
        Set(displays.compactMap { display in
            windows.contains { window in
                isFullscreenApplication(window, on: display)
            } ? display.id : nil
        })
    }

    private static func isSystemMenuBar(
        _ window: DisplayWindowSnapshot,
        on display: DisplayVisibilitySnapshot
    ) -> Bool {
        window.ownerName == "Window Server" &&
            window.isOnScreen &&
            window.layer == kCGMainMenuWindowLevel &&
            window.title == "Menubar" &&
            display.bounds.intersects(window.frame)
    }

    private static func isFullscreenApplication(
        _ window: DisplayWindowSnapshot,
        on display: DisplayVisibilitySnapshot
    ) -> Bool {
        guard
            window.isOnScreen,
            window.layer < kCGMainMenuWindowLevel,
            window.ownerName != "Window Server",
            window.ownerName != "Dock",
            window.ownerName != "Control Center",
            window.ownerName != "AeroSpaceBar",
            !excludedFullscreenOwnerBundleIdentifiers.contains(window.ownerBundleIdentifier ?? "")
        else {
            return false
        }

        let displayBounds = display.bounds
        let windowFrame = window.frame
        let tolerance = fullscreenBoundsTolerance
        let coversDisplay = windowFrame.minX <= displayBounds.minX + tolerance &&
            windowFrame.minY <= displayBounds.minY + tolerance &&
            windowFrame.maxX >= displayBounds.maxX - tolerance &&
            windowFrame.maxY >= displayBounds.maxY - tolerance

        guard coversDisplay else { return false }

        // A normal maximized window can cover a display that has no native menu
        // bar (common when "Displays have separate Spaces" is disabled).
        // Accessibility distinguishes that state from actual fullscreen.
        if
            window.accessibilitySubrole == "AXStandardWindow",
            let accessibilityFullscreen = window.accessibilityFullscreen
        {
            return accessibilityFullscreen
        }

        // Accessibility is permission-gated. When it is unavailable, applications
        // with a declared non-game category are ordinary windows; native fullscreen
        // for those applications is already detected by the macOS Space tracker.
        // Preserve the frame fallback for games and uncategorized wrappers such as
        // Civilization VI, whose launcher bundle declares no category.
        if let category = window.ownerApplicationCategory {
            return category == "public.app-category.games"
        }

        return true
    }
}
