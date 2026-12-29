// Copyright (c) 2026 Jakub Kubiak.

import Domain
@testable import Presentation
import Testing

struct WorkspaceDisplayTitleProviderTests {
    @Test
    func `numeric workspaces use monitor local labels`() {
        let spaces = ["5", "6", "7", "8"].map { Space(id: $0) }

        #expect(WorkspaceDisplayTitleProvider.titles(for: spaces) == ["5": "1", "6": "2", "7": "3", "8": "4"])
    }

    @Test
    func `named workspaces keep their real names`() {
        let spaces = ["5", "6", "K", "M"].map { Space(id: $0) }

        #expect(WorkspaceDisplayTitleProvider.titles(for: spaces) == ["5": "1", "6": "2", "K": "K", "M": "M"])
    }

    @Test
    func `labels use numeric order and do not mutate workspace I ds`() {
        let spaces = ["8", "5", "7", "6"].map { Space(id: $0) }

        let titles = WorkspaceDisplayTitleProvider.titles(for: spaces)

        #expect(titles == ["5": "1", "6": "2", "7": "3", "8": "4"])
        #expect(spaces.map(\.id) == ["8", "5", "7", "6"])
    }

    @Test
    func `complete workspace list keeps labels stable when one is not rendered`() {
        let allSpaces = ["5", "6", "7", "8"].map { Space(id: $0) }
        let renderedSpaceIDs = ["5", "7", "8"]

        let titles = WorkspaceDisplayTitleProvider.titles(for: allSpaces)
        let renderedTitles = renderedSpaceIDs.compactMap { titles[$0] }

        #expect(renderedTitles == ["1", "3", "4"])
    }
}
