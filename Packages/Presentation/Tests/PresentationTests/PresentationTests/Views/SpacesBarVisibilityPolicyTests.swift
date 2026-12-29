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

    @Test
    func `missing yabai hides the bar even when the fullscreen trigger is held`() {
        #expect(SpacesBarVisibilityPolicy.shouldHide(
            isFullscreen: true,
            isYabaiRunning: false,
            isQuickHideEnabled: true,
            isMouseHoveringMenuBar: true,
            isTriggerKeyPressed: true
        ))
    }

    private func shouldHide(
        isFullscreen: Bool,
        isHovering: Bool,
        isPressed: Bool
    ) -> Bool {
        SpacesBarVisibilityPolicy.shouldHide(
            isFullscreen: isFullscreen,
            isYabaiRunning: true,
            isQuickHideEnabled: true,
            isMouseHoveringMenuBar: isHovering,
            isTriggerKeyPressed: isPressed
        )
    }
}
