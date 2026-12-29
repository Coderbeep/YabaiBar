// Copyright (c) 2025 AeroSpaceBar by Ronen Druker.

import SwiftUI

/// A SwiftUI view that provides the menu bar extra content for YabaiBar.
///
/// Only the actions needed by this local workspace bar are exposed.
public struct AppMenuView: View {
    /// Environment action to dismiss the current modal presentation.
    @Environment(\.dismiss) var dismiss

    public init() { }

    public var body: some View {
        VStack(alignment: .center, spacing: 0) {
            MenuItemView(
                title: "About YabaiBar",
                systemImage: "info.circle"
            ) {
                showAboutWindow()
                dismiss()
            }

            MenuDivider(identifier: "1")

            MenuItemView(
                title: "Quit YabaiBar",
                systemImage: "power",
                keyboardShortcut: "q"
            ) {
                NSApplication.shared.terminate(nil)
            }
        }
        .padding(5)
        .frame(width: 220)
        .tag("app-menu-view")
    }

    // MARK: - Actions

    /// Shows the About window for the application.
    ///
    /// This method posts a notification that is handled by the AppDelegate to display
    /// the About window. The notification-based approach is used to maintain separation
    /// between the menu UI and window management logic.
    ///
    /// - Note: In a future refactor, this could be moved to a SwiftUI WindowGroup
    ///         for more direct SwiftUI-native window management.
    private func showAboutWindow() {
        NotificationCenter.default.post(name: .showAboutWindow, object: nil)
    }
}

// MARK: - Notification Names

extension Notification.Name {
    static let showAboutWindow = Notification.Name("showAboutWindow")
}

#Preview {
    AppMenuView()
}
