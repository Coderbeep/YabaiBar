// Copyright (c) 2026 Jakub Kubiak.

import Domain
import Foundation

/// The subset of yabai's display JSON used to match displays with AppKit screens.
internal struct YabaiDisplayDTO: Decodable, Sendable {
    internal let uuid: String
    internal let index: Int
}

/// The subset of yabai's Space JSON used by YabaiBar.
internal struct YabaiSpaceDTO: Decodable, Sendable {
    internal let index: Int
    internal let display: Int
    internal let hasFocus: Bool
    internal let isVisible: Bool
    internal let isNativeFullscreen: Bool

    private enum CodingKeys: String, CodingKey {
        case index
        case display
        case hasFocus = "has-focus"
        case isVisible = "is-visible"
        case isNativeFullscreen = "is-native-fullscreen"
    }
}

/// The subset of yabai's Window JSON used by YabaiBar.
internal struct YabaiWindowDTO: Decodable, Sendable {
    internal let id: Int
    internal let app: String
    internal let title: String
    internal let space: Int
    internal let hasFocus: Bool

    private enum CodingKeys: String, CodingKey {
        case id
        case app
        case title
        case space
        case hasFocus = "has-focus"
    }
}

/// A complete immutable snapshot returned by yabai.
internal struct YabaiSnapshot: Sendable {
    internal let displays: [YabaiDisplayDTO]
    internal let spaces: [YabaiSpaceDTO]
    internal let windows: [YabaiWindowDTO]

    /// Converts yabai's numeric Spaces and windows into the app's domain model.
    /// - Parameter screenIndicesByDisplayUUID: AppKit screen indices keyed by display UUID.
    internal func domainSpaces(screenIndicesByDisplayUUID: [String: Int] = [:]) -> [Space] {
        let windowsBySpace = Dictionary(grouping: windows, by: \.space)
        let screenIndicesByYabaiDisplay = Dictionary(uniqueKeysWithValues: displays.map { display in
            let screenIndex = screenIndicesByDisplayUUID[display.uuid.uppercased()] ?? display.index
            return (display.index, screenIndex)
        })

        return spaces
            .filter { !$0.isNativeFullscreen }
            .sorted { $0.index < $1.index }
            .map { space in
                let domainWindows = (windowsBySpace[space.index] ?? [])
                    .sorted { $0.id < $1.id }
                    .map { window in
                        Window(
                            id: window.id,
                            title: window.title,
                            appName: window.app,
                            isFocused: window.hasFocus,
                            workspace: String(space.index)
                        )
                    }

                return Space(
                    id: String(space.index),
                    isFocused: space.hasFocus,
                    isVisible: space.isVisible,
                    monitorId: space.display,
                    monitorAppKitNSScreenScreensId: screenIndicesByYabaiDisplay[space.display] ?? space.display,
                    windows: domainWindows
                )
            }
    }
}

/// Applies a lightweight Space query to the already rendered snapshot.
/// Window content is retained until the complete reconciliation finishes.
internal enum YabaiSpaceFocus {
    internal static func applying(_ queriedSpaces: [YabaiSpaceDTO], to currentSpaces: [Space]) -> [Space] {
        let stateByID = queriedSpaces.reduce(into: [String: (focused: Bool, visible: Bool)]()) { result, space in
            result[String(space.index)] = (space.hasFocus, space.isVisible)
        }

        return currentSpaces.map { current in
            var updated = current
            let state = stateByID[current.id]
            updated.isFocused = state?.focused ?? false
            updated.isVisible = state?.visible ?? false
            return updated
        }
    }
}
