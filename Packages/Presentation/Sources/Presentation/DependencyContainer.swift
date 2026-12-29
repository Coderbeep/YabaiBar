// Copyright (c) 2025 AeroSpaceBar by Ronen Druker.
// Modifications Copyright (c) 2026 Jakub Kubiak.
// Modified 2026-08-22 by Jakub Kubiak: Injected per-display menu bar visibility.

import AppKit
import Data
import Domain

/// Shares one set of repositories between the app and per-display panels.
@MainActor
public final class DependencyContainer {
    /// The shared instance of the dependency container.
    public static let shared = DependencyContainer()

    private init() { }

    private lazy var configurationGateway = ConfigurationRepository()
    private lazy var spacesGateway = YabaiRepository(
        iconCache: IconCache(),
        configurationGateway: configurationGateway
    )
    private lazy var systemMenuBarGateway = SystemMenuBarRepository(configurationGateway: configurationGateway)
    private lazy var keyboardShortcutsGateway = KeyboardShortcutsRepository(configurationGateway: configurationGateway)
    private lazy var featureFlagsGateway = LocalFeatureFlagsRepository()

    private lazy var appViewModel = AppViewModel(
        configurationGateway: configurationGateway,
        keyboardShortcutsGateway: keyboardShortcutsGateway
    )

    private lazy var groupsViewModel = GroupsViewModel(
        configurationGateway: configurationGateway,
        systemMenuBarGateway: systemMenuBarGateway,
        featureFlagsGateway: featureFlagsGateway
    )

    private lazy var spacesViewModel = SpacesViewModel(
        spacesGateway: spacesGateway,
        configurationGateway: configurationGateway,
        systemMenuBarGateway: systemMenuBarGateway,
        keyboardShortcutsGateway: keyboardShortcutsGateway,
        featureFlagsGateway: featureFlagsGateway
    )

    // MARK: - Public Access

    /// Gets the app view model instance.
    /// - Returns: The app view model instance
    public func getAppViewModel() -> AppViewModel {
        appViewModel
    }

    /// Gets the spaces view model instance.
    /// - Returns: The spaces view model instance
    public func getSpacesViewModel() -> SpacesViewModel {
        spacesViewModel
    }

    /// Gets the groups view model instance.
    /// - Returns: The groups view model instance
    public func getGroupsViewModel() -> GroupsViewModel {
        groupsViewModel
    }
}
