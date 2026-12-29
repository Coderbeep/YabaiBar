// Copyright (c) 2026 Jakub Kubiak.

import Foundation

/// A labeled yabai event hook that wakes YabaiBar through a Unix signal.
internal struct YabaiSignalRegistration: Equatable, Sendable {
    internal let event: String
    internal let label: String
    internal let unixSignal: Int32

    internal func action(processId: Int32) -> String {
        "/bin/kill -\(unixSignal) \(processId)"
    }

    internal func addArguments(processId: Int32) -> [String] {
        [
            "-m",
            "signal",
            "--add",
            "event=\(event)",
            "action=\(action(processId: processId))",
            "label=\(label)"
        ]
    }

    internal var removeArguments: [String] {
        ["-m", "signal", "--remove", label]
    }

    internal static let spaceStateEvents: [Self] = [
        .init(event: "space_changed", label: "yabaibar-space-changed", unixSignal: SIGUSR1),
        .init(event: "display_changed", label: "yabaibar-display-changed", unixSignal: SIGUSR1)
    ]

    internal static let fullSnapshotEvents: [Self] = [
        .init(event: "space_created", label: "yabaibar-space-created", unixSignal: SIGUSR2),
        .init(event: "space_destroyed", label: "yabaibar-space-destroyed", unixSignal: SIGUSR2),
        .init(event: "display_added", label: "yabaibar-display-added", unixSignal: SIGUSR2),
        .init(event: "display_removed", label: "yabaibar-display-removed", unixSignal: SIGUSR2),
        .init(event: "display_moved", label: "yabaibar-display-moved", unixSignal: SIGUSR2),
        .init(event: "display_resized", label: "yabaibar-display-resized", unixSignal: SIGUSR2),
        .init(event: "window_created", label: "yabaibar-window-created", unixSignal: SIGUSR2),
        .init(event: "window_destroyed", label: "yabaibar-window-destroyed", unixSignal: SIGUSR2),
        .init(event: "window_focused", label: "yabaibar-window-focused", unixSignal: SIGUSR2),
        .init(event: "window_moved", label: "yabaibar-window-moved", unixSignal: SIGUSR2),
        .init(event: "window_minimized", label: "yabaibar-window-minimized", unixSignal: SIGUSR2),
        .init(event: "window_deminimized", label: "yabaibar-window-deminimized", unixSignal: SIGUSR2),
        .init(event: "window_title_changed", label: "yabaibar-window-title-changed", unixSignal: SIGUSR2),
        .init(event: "mission_control_exit", label: "yabaibar-mission-control-exit", unixSignal: SIGUSR2)
    ]

    internal static var all: [Self] {
        spaceStateEvents + fullSnapshotEvents
    }
}

/// The fields needed to compare an installed yabai signal with YabaiBar's desired hook.
internal struct YabaiInstalledSignal: Decodable, Sendable {
    internal let label: String
    internal let event: String
    internal let action: String
}
