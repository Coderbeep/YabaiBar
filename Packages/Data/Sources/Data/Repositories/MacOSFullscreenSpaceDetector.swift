// Copyright (c) 2026 Jakub Kubiak.

import AppKit
import CoreGraphics
import Darwin
import Foundation

/// Detects the native macOS fullscreen Space currently shown on each display.
///
/// App window frames and AeroSpace's `window-is-fullscreen` field are not reliable
/// after the native fullscreen transition. WindowServer's managed Space record is the
/// source that distinguishes a fullscreen Space (`type == 4`) from a normal Space.
@MainActor
internal enum MacOSFullscreenSpaceDetector {
    private static let skyLightPath = "/System/Library/PrivateFrameworks/SkyLight.framework/SkyLight"
    private static let fullscreenSpaceType = 4

    private typealias MainConnectionIDFunction = @convention(c) () -> UInt32
    private typealias CopyManagedDisplaySpacesFunction = @convention(c) (UInt32) -> Unmanaged<CFArray>?

    /// Returns Core Graphics display IDs whose current Space is native fullscreen.
    internal static func fullscreenDisplayIDs(screens: [NSScreen]) -> Set<UInt32>? {
        guard let managedDisplaySpaces = copyManagedDisplaySpaces() else { return nil }

        let fullscreenIdentifiers = fullscreenDisplayIdentifiers(from: managedDisplaySpaces)

        return Set(screens.compactMap { screen -> UInt32? in
            guard
                let displayID = (screen.deviceDescription[
                    NSDeviceDescriptionKey("NSScreenNumber")
                ] as? NSNumber)?.uint32Value,
                let uuid = unsafe CGDisplayCreateUUIDFromDisplayID(displayID)?.takeRetainedValue(),
                let identifier = CFUUIDCreateString(nil, uuid) as String?,
                fullscreenIdentifiers.contains(identifier)
            else {
                return nil
            }

            return displayID
        })
    }

    /// Extracts display UUIDs whose current managed Space has fullscreen type `4`.
    internal static func fullscreenDisplayIdentifiers(from records: NSArray) -> Set<String> {
        Set(records.compactMap { value -> String? in
            guard
                let display = value as? NSDictionary,
                let identifier = display["Display Identifier"] as? String,
                let currentSpace = display["Current Space"] as? NSDictionary,
                let spaceType = currentSpace["type"] as? Int,
                spaceType == fullscreenSpaceType
            else {
                return nil
            }

            return identifier
        })
    }

    /// Loads the private WindowServer query dynamically so the app has no static
    /// dependency on the private SkyLight framework and can fall back safely if its
    /// symbols change in a future macOS release.
    private static func copyManagedDisplaySpaces() -> NSArray? {
        guard let framework = unsafe dlopen(skyLightPath, RTLD_LAZY) else { return nil }

        defer { unsafe dlclose(framework) }

        guard
            let mainConnectionSymbol = unsafe dlsym(framework, "CGSMainConnectionID"),
            let copySpacesSymbol = unsafe dlsym(framework, "CGSCopyManagedDisplaySpaces")
        else {
            return nil
        }

        let mainConnectionID = unsafe unsafeBitCast(
            mainConnectionSymbol,
            to: MainConnectionIDFunction.self
        )
        let copySpaces = unsafe unsafeBitCast(
            copySpacesSymbol,
            to: CopyManagedDisplaySpacesFunction.self
        )

        return unsafe copySpaces(mainConnectionID())?.takeRetainedValue() as NSArray?
    }
}
