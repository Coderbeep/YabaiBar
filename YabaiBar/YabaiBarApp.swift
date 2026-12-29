// Copyright (c) 2025 AeroSpaceBar by Ronen Druker.

import Presentation
import SwiftUI

/// The main application entry point for YabaiBar.
///
/// This app provides a menu bar interface for managing yabai Spaces and windows.
/// It displays a visual representation of spaces and their associated windows in the menu bar area.
@main
private struct YabaiBarApp: App {
    /// The application delegate that manages the menu bar panel and app lifecycle.
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    /// The app view model for managing app-level state.
    @StateObject private var appViewModel = DependencyContainer.shared.getAppViewModel()

    /// The main scene configuration for the application.
    ///
    /// This creates no scenes since the main interface
    /// is displayed in the menu bar panel rather than a traditional window.
    var body: some Scene {
        MenuBarExtra {
            AppMenuView()
        } label: {
            Image(appViewModel.activeMenuBarGlyphSymbolName)
        }
        .menuBarExtraStyle(.window)
    }
}
