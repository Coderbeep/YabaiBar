// Copyright (c) 2026 Jakub Kubiak.

@testable import Data
import Domain
import Foundation
import Testing

struct YabaiModelsTests {
    @Test
    func `maps spaces and windows into domain entities`() throws {
        let displaysData = Data(
            """
            [
              {"uuid":"PRIMARY-UUID","index":1},
              {"uuid":"EXTERNAL-UUID","index":2}
            ]
            """.utf8
        )
        let spacesData = Data(
            """
            [
              {"index":1,"display":1,"has-focus":true,"is-visible":true,"is-native-fullscreen":false},
              {"index":2,"display":1,"has-focus":false,"is-visible":false,"is-native-fullscreen":false},
              {"index":3,"display":2,"has-focus":false,"is-visible":true,"is-native-fullscreen":true}
            ]
            """.utf8
        )
        let windowsData = Data(
            """
            [
              {"id":42,"app":"Kitty","title":"Shell","space":1,"has-focus":true},
              {"id":7,"app":"Brave Browser","title":"Docs","space":2,"has-focus":false}
            ]
            """.utf8
        )

        let decoder = JSONDecoder()
        let snapshot = try YabaiSnapshot(
            displays: decoder.decode([YabaiDisplayDTO].self, from: displaysData),
            spaces: decoder.decode([YabaiSpaceDTO].self, from: spacesData),
            windows: decoder.decode([YabaiWindowDTO].self, from: windowsData)
        )

        let spaces = snapshot.domainSpaces(screenIndicesByDisplayUUID: [
            "PRIMARY-UUID": 2,
            "EXTERNAL-UUID": 1
        ])

        #expect(spaces.map(\.id) == ["1", "2"])
        #expect(spaces[0].isFocused)
        #expect(spaces[0].isVisible)
        #expect(spaces[0].monitorId == 1)
        #expect(spaces[0].monitorAppKitNSScreenScreensId == 2)
        #expect(spaces[0].windows.first?.id == 42)
        #expect(spaces[0].windows.first?.isFocused == true)
        #expect(spaces[1].windows.first?.appName == "Brave Browser")
    }

    @Test
    func `builds labeled event hooks for the current process`() {
        let registration = YabaiSignalRegistration.spaceStateEvents[0]

        #expect(registration.removeArguments == ["-m", "signal", "--remove", "yabaibar-space-changed"])
        #expect(registration.action(processId: 1_234) == "/bin/kill -30 1234")
        #expect(registration.addArguments(processId: 1_234) == [
            "-m",
            "signal",
            "--add",
            "event=space_changed",
            "action=/bin/kill -30 1234",
            "label=yabaibar-space-changed"
        ])
        #expect(Set(YabaiSignalRegistration.all.map(\.label)).count == YabaiSignalRegistration.all.count)
    }

    @Test
    func `fast focus update clears stale highlight and preserves windows`() throws {
        let queriedSpaces = try JSONDecoder().decode([YabaiSpaceDTO].self, from: Data(
            """
            [
              {"index":1,"display":1,"has-focus":false,"is-visible":false,"is-native-fullscreen":false},
              {"index":2,"display":1,"has-focus":true,"is-visible":true,"is-native-fullscreen":false}
            ]
            """.utf8
        ))
        let oldWindow = Window(id: 42, title: "Shell", appName: "Kitty", isFocused: true, workspace: "1")
        let current = [
            Space(id: "1", isFocused: true, isVisible: true, windows: [oldWindow]),
            Space(id: "2"),
            Space(id: "3", isVisible: true)
        ]

        let updated = YabaiSpaceFocus.applying(queriedSpaces, to: current)

        #expect(!updated[0].isFocused && !updated[0].isVisible)
        #expect(updated[0].windows == [oldWindow])
        #expect(updated[1].isFocused && updated[1].isVisible)
        #expect(!updated[2].isFocused && !updated[2].isVisible)
    }
}
