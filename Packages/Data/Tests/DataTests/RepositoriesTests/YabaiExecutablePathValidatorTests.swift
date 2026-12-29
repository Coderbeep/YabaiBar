// Copyright (c) 2026 Jakub Kubiak.

@testable import Data
import XCTest

final class YabaiExecutablePathValidatorTests: XCTestCase {
    func testTrimsAndAcceptsExecutablePath() {
        let result = YabaiExecutablePathValidator.validatedPath(
            "  /opt/homebrew/bin/yabai\n",
            fallback: { "/fallback/yabai" },
            isExecutable: { $0 == "/opt/homebrew/bin/yabai" }
        )

        XCTAssertEqual(result, "/opt/homebrew/bin/yabai")
    }

    func testRejectsInvalidPathInsteadOfUsingIt() {
        let result = YabaiExecutablePathValidator.validatedPath(
            "/opt/homebrew/bin/yabaiœ",
            fallback: { "/fallback/yabai" },
            isExecutable: { _ in false }
        )

        XCTAssertNil(result)
    }

    func testEmptyPathUsesAutoDetectedFallback() {
        let result = YabaiExecutablePathValidator.validatedPath(
            "",
            fallback: { "/fallback/yabai" },
            isExecutable: { $0 == "/fallback/yabai" }
        )

        XCTAssertEqual(result, "/fallback/yabai")
    }
}
