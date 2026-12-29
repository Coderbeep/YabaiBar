// Copyright (c) 2026 Jakub Kubiak.

/// Determines whether YabaiBar should be hidden for the current display mode.
internal enum SpacesBarVisibilityPolicy {
    internal static func shouldHide(
        isFullscreen: Bool,
        isSpacesEnabled: Bool,
        isYabaiRunning: Bool,
        isQuickHideEnabled: Bool,
        isMouseHoveringMenuBar: Bool,
        isTriggerKeyPressed: Bool
    ) -> Bool {
        guard isSpacesEnabled, isYabaiRunning else { return true }

        let isTriggerActive = isQuickHideEnabled &&
            isMouseHoveringMenuBar &&
            isTriggerKeyPressed

        return isFullscreen ? !isTriggerActive : isTriggerActive
    }
}
