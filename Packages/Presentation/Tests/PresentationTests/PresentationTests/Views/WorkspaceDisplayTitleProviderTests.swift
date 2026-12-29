// Copyright (c) 2026 Jakub Kubiak.

import Domain
@testable import Presentation
import XCTest

final class WorkspaceDisplayTitleProviderTests: XCTestCase {
    func testNumericWorkspacesUseMonitorLocalLabels() {
        let spaces = ["5", "6", "7", "8"].map { Space(id: $0) }

        XCTAssertEqual(
            WorkspaceDisplayTitleProvider.titles(for: spaces),
            ["5": "1", "6": "2", "7": "3", "8": "4"]
        )
    }

    func testNamedWorkspacesKeepTheirRealNames() {
        let spaces = ["5", "6", "K", "M"].map { Space(id: $0) }

        XCTAssertEqual(
            WorkspaceDisplayTitleProvider.titles(for: spaces),
            ["5": "1", "6": "2", "K": "K", "M": "M"]
        )
    }

    func testLabelsUseNumericOrderAndDoNotMutateWorkspaceIDs() {
        let spaces = ["8", "5", "7", "6"].map { Space(id: $0) }

        let titles = WorkspaceDisplayTitleProvider.titles(for: spaces)

        XCTAssertEqual(titles, ["5": "1", "6": "2", "7": "3", "8": "4"])
        XCTAssertEqual(spaces.map(\.id), ["8", "5", "7", "6"])
    }

    func testCompleteWorkspaceListKeepsLabelsStableWhenOneIsNotRendered() {
        let allSpaces = ["5", "6", "7", "8"].map { Space(id: $0) }
        let renderedSpaceIDs = ["5", "7", "8"]

        let titles = WorkspaceDisplayTitleProvider.titles(for: allSpaces)
        let renderedTitles = renderedSpaceIDs.compactMap { titles[$0] }

        XCTAssertEqual(renderedTitles, ["1", "3", "4"])
    }
}
