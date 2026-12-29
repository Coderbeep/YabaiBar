// Copyright (c) 2026 Jakub Kubiak.

@testable import Presentation
import XCTest

final class SpacesBarVisibilityPolicyTests: XCTestCase {
    func testNormalSpaceShowsBarUntilTriggerIsHeldAtMenuBar() {
        XCTAssertFalse(shouldHide(isFullscreen: false, isHovering: false, isPressed: false))
        XCTAssertFalse(shouldHide(isFullscreen: false, isHovering: true, isPressed: false))
        XCTAssertTrue(shouldHide(isFullscreen: false, isHovering: true, isPressed: true))
    }

    func testFullscreenHidesBarUntilTriggerIsHeldAtMenuBar() {
        XCTAssertTrue(shouldHide(isFullscreen: true, isHovering: false, isPressed: false))
        XCTAssertTrue(shouldHide(isFullscreen: true, isHovering: true, isPressed: false))
        XCTAssertFalse(shouldHide(isFullscreen: true, isHovering: true, isPressed: true))
    }

    private func shouldHide(
        isFullscreen: Bool,
        isHovering: Bool,
        isPressed: Bool
    ) -> Bool {
        SpacesBarVisibilityPolicy.shouldHide(
            isFullscreen: isFullscreen,
            isSpacesEnabled: true,
            isAeroSpaceRunning: true,
            isQuickHideEnabled: true,
            isMouseHoveringMenuBar: isHovering,
            isTriggerKeyPressed: isPressed
        )
    }
}
