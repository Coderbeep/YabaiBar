// Copyright (c) 2026 Jakub Kubiak.

import CoreGraphics
@testable import Data
import Testing

struct DisplayBarVisibilityDetectorTests {
    @Test
    func `fullscreen application hides only covered display`() {
        let primary = display(id: 1, x: 0)
        let secondary = display(id: 2, x: 1_440)
        let windows = [
            menuBar(on: primary),
            menuBar(on: secondary),
            application(frame: secondary.bounds)
        ]

        let visibility = DisplayBarVisibilityDetector.visibilityByDisplay(
            displays: [primary, secondary],
            windows: windows
        )

        #expect(visibility == [1: true, 2: false])
        #expect(
            DisplayBarVisibilityDetector.fullscreenApplicationDisplayIDs(
                displays: [primary, secondary],
                windows: windows
            ) == [secondary.id]
        )
    }

    @Test
    func `revealed system menu bar does not show bar over fullscreen application`() {
        let primary = display(id: 1, x: 0)

        let visibility = DisplayBarVisibilityDetector.visibilityByDisplay(
            displays: [primary],
            windows: [menuBar(on: primary), application(frame: primary.bounds)]
        )

        #expect(visibility == [1: false])
    }

    @Test
    func `maximized application leaving menu bar area does not count as fullscreen`() {
        let primary = display(id: 1, x: 0)
        let maximizedFrame = CGRect(x: 0, y: 32, width: 1_440, height: 868)

        let visibility = DisplayBarVisibilityDetector.visibilityByDisplay(
            displays: [primary],
            windows: [menuBar(on: primary), application(frame: maximizedFrame)]
        )

        #expect(visibility == [1: true])
        #expect(
            DisplayBarVisibilityDetector.fullscreenApplicationDisplayIDs(
                displays: [primary],
                windows: [application(frame: maximizedFrame)]
            )
            .isEmpty
        )
    }

    @Test
    func `yabai bar panel does not count as fullscreen application`() {
        let primary = display(id: 1, x: 0)
        let panel = DisplayWindowSnapshot(
            frame: primary.bounds,
            title: nil,
            layer: Int(kCGNormalWindowLevel),
            ownerName: "YabaiBar",
            ownerBundleIdentifier: "com.coderbeep.YabaiBar",
            ownerApplicationCategory: nil,
            accessibilitySubrole: nil,
            accessibilityFullscreen: nil,
            isOnScreen: true
        )

        #expect(
            DisplayBarVisibilityDetector.fullscreenApplicationDisplayIDs(
                displays: [primary],
                windows: [panel]
            )
            .isEmpty
        )
    }

    @Test
    func `native fullscreen state hides bar when window frame leaves menu bar area`() {
        let primary = display(id: 1, x: 0)
        let fullscreenFrameReportedAfterTransition = CGRect(x: 0, y: 32, width: 1_440, height: 868)

        let visibility = DisplayBarVisibilityDetector.visibilityByDisplay(
            displays: [primary],
            windows: [menuBar(on: primary), application(frame: fullscreenFrameReportedAfterTransition)],
            fullscreenDisplayIDs: [primary.id]
        )

        #expect(visibility == [1: false])
    }

    @Test
    func `missing system menu bar hides bar`() {
        let primary = display(id: 1, x: 0)

        let visibility = DisplayBarVisibilityDetector.visibilityByDisplay(
            displays: [primary],
            windows: []
        )

        #expect(visibility == [1: false])
    }

    @Test
    func `standard maximized accessibility window does not count as fullscreen`() {
        let primary = display(id: 1, x: 0)
        let maximizedWindow = application(
            frame: primary.bounds,
            accessibilitySubrole: "AXStandardWindow",
            accessibilityFullscreen: false
        )

        #expect(
            DisplayBarVisibilityDetector.fullscreenApplicationDisplayIDs(
                displays: [primary],
                windows: [maximizedWindow]
            )
            .isEmpty
        )
    }

    @Test
    func `standard accessibility fullscreen window counts as fullscreen`() {
        let primary = display(id: 1, x: 0)
        let fullscreenWindow = application(
            frame: primary.bounds,
            accessibilitySubrole: "AXStandardWindow",
            accessibilityFullscreen: true
        )

        #expect(
            DisplayBarVisibilityDetector.fullscreenApplicationDisplayIDs(
                displays: [primary],
                windows: [fullscreenWindow]
            ) == [primary.id]
        )
    }

    @Test
    func `window without accessibility state retains exclusive game fallback`() {
        let primary = display(id: 1, x: 0)

        #expect(
            DisplayBarVisibilityDetector.fullscreenApplicationDisplayIDs(
                displays: [primary],
                windows: [application(frame: primary.bounds)]
            ) == [primary.id]
        )
    }

    @Test
    func `categorized standard application does not use exclusive game fallback`() {
        let primary = display(id: 1, x: 0)
        let maximizedWindow = application(
            frame: primary.bounds,
            ownerApplicationCategory: "public.app-category.developer-tools"
        )

        #expect(
            DisplayBarVisibilityDetector.fullscreenApplicationDisplayIDs(
                displays: [primary],
                windows: [maximizedWindow]
            )
            .isEmpty
        )
    }

    @Test
    func `notification center full display support window does not count as fullscreen`() {
        let primary = display(id: 1, x: 0)
        let notificationCenterSupportWindow = DisplayWindowSnapshot(
            frame: primary.bounds,
            title: "Notification Center",
            layer: Int(kCGMainMenuWindowLevel) - 3,
            ownerName: "Notification Centre",
            ownerBundleIdentifier: "com.apple.notificationcenterui",
            ownerApplicationCategory: nil,
            accessibilitySubrole: nil,
            accessibilityFullscreen: nil,
            isOnScreen: true
        )
        let windows = [menuBar(on: primary), notificationCenterSupportWindow]

        #expect(
            DisplayBarVisibilityDetector.fullscreenApplicationDisplayIDs(
                displays: [primary],
                windows: windows
            )
            .isEmpty
        )
        #expect(
            DisplayBarVisibilityDetector.visibilityByDisplay(
                displays: [primary],
                windows: windows
            ) == [primary.id: true]
        )
    }

    @Test
    func `notification center support window does not affect other displays`() {
        let primary = display(id: 1, x: 0)
        let secondary = display(id: 2, x: 1_440)
        let notificationCenterSupportWindow = DisplayWindowSnapshot(
            frame: secondary.bounds,
            title: "Notification Center",
            layer: Int(kCGMainMenuWindowLevel) - 3,
            ownerName: "Notification Centre",
            ownerBundleIdentifier: "com.apple.notificationcenterui",
            ownerApplicationCategory: nil,
            accessibilitySubrole: nil,
            accessibilityFullscreen: nil,
            isOnScreen: true
        )

        #expect(
            DisplayBarVisibilityDetector.visibilityByDisplay(
                displays: [primary, secondary],
                windows: [menuBar(on: primary), menuBar(on: secondary), notificationCenterSupportWindow]
            ) == [primary.id: true, secondary.id: true]
        )
    }

    private func display(id: UInt32, x: CGFloat) -> DisplayVisibilitySnapshot {
        DisplayVisibilitySnapshot(id: id, bounds: CGRect(x: x, y: 0, width: 1_440, height: 900))
    }

    private func menuBar(on display: DisplayVisibilitySnapshot) -> DisplayWindowSnapshot {
        DisplayWindowSnapshot(
            frame: CGRect(x: display.bounds.minX, y: display.bounds.minY, width: display.bounds.width, height: 32),
            title: "Menubar",
            layer: Int(kCGMainMenuWindowLevel),
            ownerName: "Window Server",
            ownerBundleIdentifier: nil,
            ownerApplicationCategory: nil,
            accessibilitySubrole: nil,
            accessibilityFullscreen: nil,
            isOnScreen: true
        )
    }

    private func application(
        frame: CGRect,
        ownerApplicationCategory: String? = nil,
        accessibilitySubrole: String? = nil,
        accessibilityFullscreen: Bool? = nil
    ) -> DisplayWindowSnapshot {
        DisplayWindowSnapshot(
            frame: frame,
            title: "Document",
            layer: Int(kCGNormalWindowLevel),
            ownerName: "Test Application",
            ownerBundleIdentifier: "com.example.test-application",
            ownerApplicationCategory: ownerApplicationCategory,
            accessibilitySubrole: accessibilitySubrole,
            accessibilityFullscreen: accessibilityFullscreen,
            isOnScreen: true
        )
    }
}
