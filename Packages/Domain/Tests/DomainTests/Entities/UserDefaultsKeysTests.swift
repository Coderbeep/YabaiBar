// Copyright (c) 2026 AeroSpaceBar by Ronen Druker.

import Domain
import Foundation
import Testing

struct UserDefaultsKeysTests {
    @Test
    func `migrates preferences once without overwriting current values`() throws {
        let suite = UUID().uuidString
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }

        let legacy = "com.aerospacebar.preferences."
        defaults.set("debug", forKey: legacy + "logLevel")
        defaults.set(false, forKey: legacy + "enablePerformanceMetrics")
        defaults.set("/custom/config.toml", forKey: legacy + "configFilePath")
        defaults.set(true, forKey: legacy + "hasAskedForScreenCapturePermissions")
        defaults.set(false, forKey: UserDefaultsKeys.hasAskedForScreenCapturePermissions.rawValue)

        UserDefaultsKeys.migrateLegacyPreferences(in: defaults)
        UserDefaultsKeys.migrateLegacyPreferences(in: defaults)

        #expect(defaults.string(forKey: "com.yabaibar.preferences.logLevel") == "debug")
        #expect(defaults.object(forKey: "com.yabaibar.preferences.enablePerformanceMetrics") as? Bool == false)
        #expect(defaults.string(forKey: "com.yabaibar.preferences.configFilePath") == "/custom/config.toml")
        #expect(defaults
            .object(forKey: "com.yabaibar.preferences.hasAskedForScreenCapturePermissions") as? Bool == false)
        for key in UserDefaultsKeys.allCases {
            #expect(defaults.object(forKey: legacy + String(describing: key)) == nil)
        }
    }
}
