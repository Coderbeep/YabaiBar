// Copyright (c) 2026 Jakub Kubiak.

@testable import Presentation
import Testing

struct SpacesBarVisibilityPolicyTests {
    @Test
    func `normal space shows bar until trigger is held at menu bar`() {
        #expect(!shouldHide(isFullscreen: false, isHovering: false, isPressed: false))
        #expect(!shouldHide(isFullscreen: false, isHovering: true, isPressed: false))
        #expect(shouldHide(isFullscreen: false, isHovering: true, isPressed: true))
    }

    @Test
    func `fullscreen hides bar until trigger is held at menu bar`() {
        #expect(shouldHide(isFullscreen: true, isHovering: false, isPressed: false))
        #expect(shouldHide(isFullscreen: true, isHovering: true, isPressed: false))
        #expect(!shouldHide(isFullscreen: true, isHovering: true, isPressed: true))
    }

    private func shouldHide(
        isFullscreen: Bool,
        isHovering: Bool,
        isPressed: Bool
    ) -> Bool {
        SpacesBarVisibilityPolicy.shouldHide(
            isFullscreen: isFullscreen,
            isSpacesEnabled: true,
            isYabaiRunning: true,
            isQuickHideEnabled: true,
            isMouseHoveringMenuBar: isHovering,
            isTriggerKeyPressed: isPressed
        )
    }
}
