// Copyright (c) 2026 Jakub Kubiak.

import CoreGraphics
@testable import Data
import XCTest

final class DisplayBarVisibilityDetectorTests: XCTestCase {
    func testFullscreenApplicationHidesOnlyCoveredDisplay() {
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

        XCTAssertEqual(visibility, [1: true, 2: false])
        XCTAssertEqual(
            DisplayBarVisibilityDetector.fullscreenApplicationDisplayIDs(
                displays: [primary, secondary],
                windows: windows
            ),
            [secondary.id]
        )
    }

    func testRevealedSystemMenuBarDoesNotShowBarOverFullscreenApplication() {
        let primary = display(id: 1, x: 0)

        let visibility = DisplayBarVisibilityDetector.visibilityByDisplay(
            displays: [primary],
            windows: [menuBar(on: primary), application(frame: primary.bounds)]
        )

        XCTAssertEqual(visibility, [1: false])
    }

    func testMaximizedApplicationLeavingMenuBarAreaDoesNotCountAsFullscreen() {
        let primary = display(id: 1, x: 0)
        let maximizedFrame = CGRect(x: 0, y: 32, width: 1_440, height: 868)

        let visibility = DisplayBarVisibilityDetector.visibilityByDisplay(
            displays: [primary],
            windows: [menuBar(on: primary), application(frame: maximizedFrame)]
        )

        XCTAssertEqual(visibility, [1: true])
        XCTAssertEqual(
            DisplayBarVisibilityDetector.fullscreenApplicationDisplayIDs(
                displays: [primary],
                windows: [application(frame: maximizedFrame)]
            ),
            []
        )
    }

    func testAeroSpaceBarPanelDoesNotCountAsFullscreenApplication() {
        let primary = display(id: 1, x: 0)
        let panel = DisplayWindowSnapshot(
            frame: primary.bounds,
            title: nil,
            layer: Int(kCGNormalWindowLevel),
            ownerName: "AeroSpaceBar",
            ownerBundleIdentifier: "com.rdrkr.AeroSpaceBar",
            ownerApplicationCategory: nil,
            accessibilitySubrole: nil,
            accessibilityFullscreen: nil,
            isOnScreen: true
        )

        XCTAssertEqual(
            DisplayBarVisibilityDetector.fullscreenApplicationDisplayIDs(
                displays: [primary],
                windows: [panel]
            ),
            []
        )
    }

    func testNativeFullscreenStateHidesBarWhenWindowFrameLeavesMenuBarArea() {
        let primary = display(id: 1, x: 0)
        let fullscreenFrameReportedAfterTransition = CGRect(x: 0, y: 32, width: 1_440, height: 868)

        let visibility = DisplayBarVisibilityDetector.visibilityByDisplay(
            displays: [primary],
            windows: [menuBar(on: primary), application(frame: fullscreenFrameReportedAfterTransition)],
            fullscreenDisplayIDs: [primary.id]
        )

        XCTAssertEqual(visibility, [1: false])
    }

    func testMissingSystemMenuBarHidesBar() {
        let primary = display(id: 1, x: 0)

        let visibility = DisplayBarVisibilityDetector.visibilityByDisplay(
            displays: [primary],
            windows: []
        )

        XCTAssertEqual(visibility, [1: false])
    }

    func testStandardMaximizedAccessibilityWindowDoesNotCountAsFullscreen() {
        let primary = display(id: 1, x: 0)
        let maximizedWindow = application(
            frame: primary.bounds,
            accessibilitySubrole: "AXStandardWindow",
            accessibilityFullscreen: false
        )

        XCTAssertEqual(
            DisplayBarVisibilityDetector.fullscreenApplicationDisplayIDs(
                displays: [primary],
                windows: [maximizedWindow]
            ),
            []
        )
    }

    func testStandardAccessibilityFullscreenWindowCountsAsFullscreen() {
        let primary = display(id: 1, x: 0)
        let fullscreenWindow = application(
            frame: primary.bounds,
            accessibilitySubrole: "AXStandardWindow",
            accessibilityFullscreen: true
        )

        XCTAssertEqual(
            DisplayBarVisibilityDetector.fullscreenApplicationDisplayIDs(
                displays: [primary],
                windows: [fullscreenWindow]
            ),
            [primary.id]
        )
    }

    func testWindowWithoutAccessibilityStateRetainsExclusiveGameFallback() {
        let primary = display(id: 1, x: 0)

        XCTAssertEqual(
            DisplayBarVisibilityDetector.fullscreenApplicationDisplayIDs(
                displays: [primary],
                windows: [application(frame: primary.bounds)]
            ),
            [primary.id]
        )
    }

    func testCategorizedStandardApplicationDoesNotUseExclusiveGameFallback() {
        let primary = display(id: 1, x: 0)
        let maximizedWindow = application(
            frame: primary.bounds,
            ownerApplicationCategory: "public.app-category.developer-tools"
        )

        XCTAssertEqual(
            DisplayBarVisibilityDetector.fullscreenApplicationDisplayIDs(
                displays: [primary],
                windows: [maximizedWindow]
            ),
            []
        )
    }

    func testNotificationCenterFullDisplaySupportWindowDoesNotCountAsFullscreen() {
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

        XCTAssertEqual(
            DisplayBarVisibilityDetector.fullscreenApplicationDisplayIDs(
                displays: [primary],
                windows: windows
            ),
            []
        )
        XCTAssertEqual(
            DisplayBarVisibilityDetector.visibilityByDisplay(
                displays: [primary],
                windows: windows
            ),
            [primary.id: true]
        )
    }

    func testNotificationCenterSupportWindowDoesNotAffectOtherDisplays() {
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

        XCTAssertEqual(
            DisplayBarVisibilityDetector.visibilityByDisplay(
                displays: [primary, secondary],
                windows: [menuBar(on: primary), menuBar(on: secondary), notificationCenterSupportWindow]
            ),
            [primary.id: true, secondary.id: true]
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
