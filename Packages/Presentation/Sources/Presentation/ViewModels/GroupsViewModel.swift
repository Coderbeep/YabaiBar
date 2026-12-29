// Copyright (c) 2025 AeroSpaceBar by Ronen Druker.

import Combine
import Domain
import Foundation
import SwiftUI

/// A view model that manages group configuration for menu bar applications.
///
/// This class coordinates the grouping of menu bar applications, allowing users
/// to organize apps into groups for better visual organization in the menu bar.
@MainActor
public final class GroupsViewModel: ObservableObject {
    // MARK: - Published Properties

    /// Whether to show groups in the interface.
    @Published var showGroups: Bool {
        didSet {
            Task { [self] in
                await configurationGateway.setShowGroups(showGroups)
            }
        }
    }

    /// The current group configuration.
    @Published var groups: [Domain.Group] {
        didSet {
            Task { [self] in
                await configurationGateway.setGroups(groups)
            }
        }
    }

    /// The current list of menu bar applications.
    @Published var menuBarApps: [MenuBarApp]

    /// Whether groups functionality is enabled via feature flags.
    @Published var isGroupsFeatureEnabled: Bool

    /// The current groups appearance mode.
    @Published var groupsAppearanceMode: GroupsAppearanceMode {
        didSet {
            Task { [self] in
                await configurationGateway.setGroupsAppearanceMode(groupsAppearanceMode)
            }
        }
    }

    /// The current spaces appearance mode (used to restrict groups appearance mode).
    @Published var spacesAppearanceMode: SpacesAppearanceMode

    /// Returns the available groups appearance modes based on the current spaces appearance mode.
    /// When spaces are in per-space mode, match-spaces option is not available.
    @Published var availableGroupsAppearanceModes: [GroupsAppearanceMode]

    /// Consolidated global groups color properties.
    @Published var globalGroupsColorProperties: ColorProperties {
        didSet {
            Task { [self] in
                await configurationGateway.setGlobalGroupsColorProperties(globalGroupsColorProperties)
            }
        }
    }

    /// Global geometric properties for groups.
    @Published var globalGroupsGeometricProperties: GeometricProperties {
        didSet {
            Task { [self] in
                await configurationGateway.setGlobalGroupsGeometricProperties(globalGroupsGeometricProperties)
            }
        }
    }

    /// Global effect properties for groups.
    @Published var globalGroupsEffectProperties: EffectProperties {
        didSet {
            Task { [self] in
                await configurationGateway.setGlobalGroupsEffectProperties(globalGroupsEffectProperties)
            }
        }
    }

    /// Consolidated global space color properties.
    @Published var globalSpacesColorProperties: ColorProperties

    /// Global geometric properties for spaces.
    @Published var globalSpacesGeometricProperties: GeometricProperties

    /// Global effect properties for spaces.
    @Published var globalSpacesEffectProperties: EffectProperties

    /// The current theme mode.
    @Published var themeMode: ThemeMode

    /// The current theme preset.
    @Published var themePresetColorProperties: ThemePresetColorProperties

    /// The current theme preset geometric properties.
    @Published var themePresetGeometricProperties: GeometricProperties

    /// The current theme preset effect properties.
    @Published var themePresetEffectProperties: EffectProperties

    /// The current menu bar height.
    @Published var menuBarHeight: Double

    /// Whether to show the Apple Button as a space background.
    @Published var showAppleButtonAsSpace: Bool

    /// The detected Apple Button (Apple menu icon) frame.
    @Published var appleButtonFrame: CGRect

    /// The color properties for the Apple Button space element (per-space mode).
    @Published var appleButtonColorProperties: ColorProperties

    /// The geometric properties for the Apple Button space element (per-space mode).
    @Published var appleButtonGeometricProperties: GeometricProperties

    /// The effect properties for the Apple Button space element (per-space mode).
    @Published var appleButtonEffectProperties: EffectProperties

    /// Whether the foreground color overlay is enabled.
    @Published var showForegroundOverlay: Bool {
        didSet {
            Task { [self] in
                await configurationGateway.setShowForegroundOverlay(showForegroundOverlay)
            }
        }
    }

    private let configurationGateway: ConfigurationGateway
    private let systemMenuBarGateway: SystemMenuBarGateway
    private let featureFlagsGateway: FeatureFlagsGateway

    /// Cancellable subscriptions for Combine publishers.
    private var cancellables: Set<AnyCancellable> = []

    // MARK: - Private Constants

    /// All cases of GroupsAppearanceMode without matchSpaces.
    private static let restrictedGroupsAppearanceMode = GroupsAppearanceMode.allCases
        .filter { $0 != .matchSpaces }

    // MARK: - Initialization

    init(
        configurationGateway: ConfigurationGateway,
        systemMenuBarGateway: SystemMenuBarGateway,
        featureFlagsGateway: FeatureFlagsGateway
    ) {
        self.configurationGateway = configurationGateway
        self.systemMenuBarGateway = systemMenuBarGateway
        self.featureFlagsGateway = featureFlagsGateway

        // Initialize with current values
        showGroups = configurationGateway.showGroupsPublisher.blockingFirst()
        groups = configurationGateway.groupsPublisher.blockingFirst()
        menuBarApps = systemMenuBarGateway.menuBarAppsPublisher.blockingFirst()
        isGroupsFeatureEnabled = featureFlagsGateway.featureFlagsPublisher.blockingFirst().enableGroups
        spacesAppearanceMode = configurationGateway.spacesAppearanceModePublisher.blockingFirst()
        groupsAppearanceMode = configurationGateway.groupsAppearanceModePublisher.blockingFirst()
        globalGroupsColorProperties = configurationGateway.globalGroupsColorPropertiesPublisher.blockingFirst()
        globalGroupsGeometricProperties = configurationGateway.globalGroupsGeometricPropertiesPublisher.blockingFirst()
        globalGroupsEffectProperties = configurationGateway.globalGroupsEffectPropertiesPublisher.blockingFirst()
        globalSpacesColorProperties = configurationGateway.globalSpacesColorPropertiesPublisher.blockingFirst()
        globalSpacesGeometricProperties = configurationGateway.globalSpacesGeometricPropertiesPublisher.blockingFirst()
        globalSpacesEffectProperties = configurationGateway.globalSpacesEffectPropertiesPublisher.blockingFirst()
        themeMode = configurationGateway.themeModePublisher.blockingFirst()
        themePresetColorProperties = configurationGateway.themePresetColorPropertiesPublisher.blockingFirst()
        themePresetGeometricProperties = configurationGateway.themePresetGeometricPropertiesPublisher.blockingFirst()
        themePresetEffectProperties = configurationGateway.themePresetEffectPropertiesPublisher.blockingFirst()
        menuBarHeight = systemMenuBarGateway.menuBarHeightPublisher.blockingFirst()
        showAppleButtonAsSpace = configurationGateway.showAppleButtonAsSpacePublisher.blockingFirst()
        appleButtonFrame = systemMenuBarGateway.appleButtonFramePublisher.blockingFirst()
        appleButtonColorProperties = configurationGateway.appleButtonColorPropertiesPublisher.blockingFirst()
        appleButtonGeometricProperties = configurationGateway.appleButtonGeometricPropertiesPublisher.blockingFirst()
        appleButtonEffectProperties = configurationGateway.appleButtonEffectPropertiesPublisher.blockingFirst()
        showForegroundOverlay = configurationGateway.showForegroundOverlayPublisher.blockingFirst()

        availableGroupsAppearanceModes = GroupsAppearanceMode.allCases
        if spacesAppearanceMode == .perSpace {
            availableGroupsAppearanceModes = Self.restrictedGroupsAppearanceMode
        }

        setupReactiveSubscriptions()
    }

    // MARK: - Private Helper Methods

    /// Updates group configurations when the menu bar apps count changes.
    /// - Parameters:
    ///   - oldCount: The previous number of menu bar apps
    ///   - newCount: The new number of menu bar apps
    private func updateGroupConfigurationsForMenuBarAppsChange(oldCount: Int, newCount: Int) {
        // If newCount is 0, it might be a transient state (e.g. app launch or rapid updates).
        // We should not wipe out groups in this case.
        guard newCount > 0 else { return }

        guard !groups.isEmpty else { return }

        var updatedGroups = groups

        for groupIndex in 0 ..< updatedGroups.count {
            let group = updatedGroups[groupIndex]

            // Update groups that had endIndex equal to the old count
            if group.endIndex == oldCount {
                updatedGroups[groupIndex].endIndex = newCount
            }
            // If the group's end index is greater than the new count, cap it
            else if group.endIndex > newCount {
                updatedGroups[groupIndex].endIndex = newCount
            }
        }

        // Remove groups that are now invalid (startIndex > newCount)
        updatedGroups.removeAll { group in
            group.startIndex > newCount
        }

        groups = updatedGroups
    }

    // MARK: - Private Methods

    /// Setup reactive subscriptions to configuration and menu bar apps.
    private func setupReactiveSubscriptions() {
        setupBasicSubscriptions()
        setupGroupsAppearanceSubscriptions()
        setupMenuBarAppsSubscriptions()
    }

    /// Setup subscriptions for basic configuration changes
    private func setupBasicSubscriptions() {
        // Subscribe to configuration changes
        configurationGateway.showGroupsPublisher
            .assign(to: &$showGroups)

        configurationGateway.groupsPublisher
            .assign(to: &$groups)

        // Subscribe to menu bar apps changes
        systemMenuBarGateway.menuBarAppsPublisher
            .assign(to: &$menuBarApps)

        // Subscribe to feature flags changes
        featureFlagsGateway.featureFlagsPublisher
            .sink { [weak self] featureFlags in
                if self?.isGroupsFeatureEnabled != featureFlags.enableGroups {
                    self?.isGroupsFeatureEnabled = featureFlags.enableGroups
                }
            }
            .store(in: &cancellables)
    }

    /// Setup subscriptions for groups global appearance configuration changes
    private func setupGroupsAppearanceSubscriptions() {
        // Subscribe to groups appearance mode changes
        configurationGateway.groupsAppearanceModePublisher
            .assign(to: &$groupsAppearanceMode)

        // Subscribe to spaces appearance mode changes
        configurationGateway.spacesAppearanceModePublisher
            .sink { [weak self] spacesAppearanceMode in
                guard let self else { return }

                // If spaces switched to per-space mode and groups are in matchSpaces mode,
                // automatically switch groups to allGroups mode
                if
                    spacesAppearanceMode == .perSpace,
                    availableGroupsAppearanceModes != Self.restrictedGroupsAppearanceMode
                {
                    availableGroupsAppearanceModes = Self.restrictedGroupsAppearanceMode

                    if !availableGroupsAppearanceModes.contains(groupsAppearanceMode) {
                        groupsAppearanceMode = .allGroups
                    }
                } else {
                    availableGroupsAppearanceModes = GroupsAppearanceMode.allCases
                }

                if self.spacesAppearanceMode != spacesAppearanceMode {
                    self.spacesAppearanceMode = spacesAppearanceMode
                }
            }
            .store(in: &cancellables)

        configurationGateway.globalGroupsColorPropertiesPublisher
            .assign(to: &$globalGroupsColorProperties)

        configurationGateway.globalGroupsGeometricPropertiesPublisher
            .assign(to: &$globalGroupsGeometricProperties)

        configurationGateway.globalGroupsEffectPropertiesPublisher
            .assign(to: &$globalGroupsEffectProperties)

        configurationGateway.globalSpacesColorPropertiesPublisher
            .assign(to: &$globalSpacesColorProperties)

        configurationGateway.globalSpacesGeometricPropertiesPublisher
            .assign(to: &$globalSpacesGeometricProperties)

        configurationGateway.globalSpacesEffectPropertiesPublisher
            .assign(to: &$globalSpacesEffectProperties)

        configurationGateway.themeModePublisher
            .assign(to: &$themeMode)

        configurationGateway.themePresetColorPropertiesPublisher
            .assign(to: &$themePresetColorProperties)

        configurationGateway.themePresetGeometricPropertiesPublisher
            .assign(to: &$themePresetGeometricProperties)

        configurationGateway.themePresetEffectPropertiesPublisher
            .assign(to: &$themePresetEffectProperties)

        systemMenuBarGateway.menuBarHeightPublisher
            .assign(to: &$menuBarHeight)

        configurationGateway.showAppleButtonAsSpacePublisher
            .assign(to: &$showAppleButtonAsSpace)

        systemMenuBarGateway.appleButtonFramePublisher
            .assign(to: &$appleButtonFrame)

        configurationGateway.appleButtonColorPropertiesPublisher
            .assign(to: &$appleButtonColorProperties)

        configurationGateway.appleButtonGeometricPropertiesPublisher
            .assign(to: &$appleButtonGeometricProperties)

        configurationGateway.appleButtonEffectPropertiesPublisher
            .assign(to: &$appleButtonEffectProperties)

        configurationGateway.showForegroundOverlayPublisher
            .sink { [weak self] value in
                if self?.showForegroundOverlay != value {
                    self?.showForegroundOverlay = value
                }
            }
            .store(in: &cancellables)
    }

    /// Setup menu bar apps subscription with change handling
    private func setupMenuBarAppsSubscriptions() {
        systemMenuBarGateway.menuBarAppsPublisher
            .sink { [weak self] newMenuBarApps in
                guard let self else { return }

                let oldCount = menuBarApps.count
                let newCount = newMenuBarApps.count

                menuBarApps = newMenuBarApps

                // Update group configurations when menu bar apps count changes
                if oldCount != newCount {
                    updateGroupConfigurationsForMenuBarAppsChange(
                        oldCount: oldCount,
                        newCount: newCount
                    )
                }
            }
            .store(in: &cancellables)
    }
}
