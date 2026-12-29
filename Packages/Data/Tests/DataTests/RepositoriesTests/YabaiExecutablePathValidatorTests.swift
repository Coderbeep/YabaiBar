// Copyright (c) 2026 Jakub Kubiak.

@testable import Data
import Testing

struct YabaiExecutablePathValidatorTests {
    @Test
    func `trims and accepts executable path`() {
        let result = YabaiExecutablePathValidator.validatedPath(
            "  /opt/homebrew/bin/yabai\n",
            fallback: { "/fallback/yabai" },
            isExecutable: { $0 == "/opt/homebrew/bin/yabai" }
        )

        #expect(result == "/opt/homebrew/bin/yabai")
    }

    @Test
    func `rejects invalid path instead of using it`() {
        let result = YabaiExecutablePathValidator.validatedPath(
            "/opt/homebrew/bin/yabaiœ",
            fallback: { "/fallback/yabai" },
            isExecutable: { _ in false }
        )

        #expect(result == nil)
    }

    @Test
    func `empty path uses auto detected fallback`() {
        let result = YabaiExecutablePathValidator.validatedPath(
            "",
            fallback: { "/fallback/yabai" },
            isExecutable: { $0 == "/fallback/yabai" }
        )

        #expect(result == "/fallback/yabai")
    }
}
