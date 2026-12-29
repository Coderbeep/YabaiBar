// Copyright (c) 2025 AeroSpaceBar by Ronen Druker.

import Foundation

/// Preferences read before the TOML configuration is available.
public enum UserDefaultsKeys: String, CaseIterable {
    // MARK: - Logger Configuration

    /// The current log level for application logging.
    case logLevel = "com.yabaibar.preferences.logLevel"

    /// Whether to enable performance metrics collection and logging.
    case enablePerformanceMetrics = "com.yabaibar.preferences.enablePerformanceMetrics"

    // MARK: - System Integration (kept for bootstrap)

    /// The path to the configuration file (stored in UserDefaults to bootstrap TOML loading).
    case configFilePath = "com.yabaibar.preferences.configFilePath"

    // MARK: - Screen Capture Permissions

    /// Whether the user has been asked for screen capture permissions.
    case hasAskedForScreenCapturePermissions = "com.yabaibar.preferences.hasAskedForScreenCapturePermissions"

    /// Import settings from earlier YabaiBar builds without replacing newer values.
    public static func migrateLegacyPreferences(in defaults: UserDefaults = .standard) {
        for key in allCases {
            let legacyKey = "com.aerospacebar.preferences.\(key)"
            guard let value = defaults.object(forKey: legacyKey) else { continue }

            if defaults.object(forKey: key.rawValue) == nil {
                defaults.set(value, forKey: key.rawValue)
            }
            defaults.removeObject(forKey: legacyKey)
        }
    }
}
