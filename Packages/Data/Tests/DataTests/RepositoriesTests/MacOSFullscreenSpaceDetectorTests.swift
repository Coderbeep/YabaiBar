// Copyright (c) 2026 Jakub Kubiak.

@testable import Data
import Foundation
import XCTest

@MainActor
final class MacOSFullscreenSpaceDetectorTests: XCTestCase {
    func testExtractsOnlyDisplaysShowingNativeFullscreenSpaces() {
        let records: NSArray = [
            [
                "Display Identifier": "NORMAL-DISPLAY",
                "Current Space": ["type": 0]
            ],
            [
                "Display Identifier": "FULLSCREEN-DISPLAY",
                "Current Space": ["type": 4]
            ]
        ]

        let identifiers = MacOSFullscreenSpaceDetector.fullscreenDisplayIdentifiers(from: records)

        XCTAssertEqual(identifiers, ["FULLSCREEN-DISPLAY"])
    }

    func testIgnoresMalformedManagedSpaceRecords() {
        let records: NSArray = [
            ["Display Identifier": "MISSING-CURRENT-SPACE"],
            ["Current Space": ["type": 4]],
            [
                "Display Identifier": "UNKNOWN-TYPE",
                "Current Space": ["type": 99]
            ]
        ]

        let identifiers = MacOSFullscreenSpaceDetector.fullscreenDisplayIdentifiers(from: records)

        XCTAssertTrue(identifiers.isEmpty)
    }
}
