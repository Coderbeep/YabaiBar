// Copyright (c) 2026 Jakub Kubiak.

@testable import Data
import XCTest

final class AeroSpaceExecutablePathValidatorTests: XCTestCase {
    func testTrimsAndAcceptsExecutablePath() {
        let result = AeroSpaceExecutablePathValidator.validatedPath(
            "  /opt/homebrew/bin/aerospace\n",
            fallback: { "/fallback/aerospace" },
            isExecutable: { $0 == "/opt/homebrew/bin/aerospace" }
        )

        XCTAssertEqual(result, "/opt/homebrew/bin/aerospace")
    }

    func testRejectsInvalidPathInsteadOfUsingIt() {
        let result = AeroSpaceExecutablePathValidator.validatedPath(
            "/opt/homebrew/bin/aerospaceœ",
            fallback: { "/fallback/aerospace" },
            isExecutable: { _ in false }
        )

        XCTAssertNil(result)
    }

    func testEmptyPathUsesAutoDetectedFallback() {
        let result = AeroSpaceExecutablePathValidator.validatedPath(
            "",
            fallback: { "/fallback/aerospace" },
            isExecutable: { $0 == "/fallback/aerospace" }
        )

        XCTAssertEqual(result, "/fallback/aerospace")
    }
}
