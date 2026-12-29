// Copyright (c) 2026 Jakub Kubiak.

@testable import Data
import Foundation
import Testing

@MainActor
struct MacOSFullscreenSpaceDetectorTests {
    @Test
    func `extracts only displays showing native fullscreen spaces`() {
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

        #expect(identifiers == ["FULLSCREEN-DISPLAY"])
    }

    @Test
    func `ignores malformed managed space records`() {
        let records: NSArray = [
            ["Display Identifier": "MISSING-CURRENT-SPACE"],
            ["Current Space": ["type": 4]],
            [
                "Display Identifier": "UNKNOWN-TYPE",
                "Current Space": ["type": 99]
            ]
        ]

        let identifiers = MacOSFullscreenSpaceDetector.fullscreenDisplayIdentifiers(from: records)

        #expect(identifiers.isEmpty)
    }
}
