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
            Task.detached(priority: .utility) { [self] in
                await setShowGroupsUseCase.execute(value: showGroups)
            }
        }
    }

    /// The current group configuration.
    @Published var groups: [Domain.Group] {
        didSet {
            Task.detached(priority: .utility) { [self] in
                await setGroupsUseCase.execute(value: groups)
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
            Task.detached(priority: .utility) { [self] in
                await setGroupsAppearanceModeUseCase.execute(mode: groupsAppearanceMode)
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
            Task.detached(priority: .utility) { [self] in
                await setGlobalGroupsColorPropertiesUseCase.execute(value: globalGroupsColorProperties)
            }
        }
    }

    /// Global geometric properties for groups.
    @Published var globalGroupsGeometricProperties: GeometricProperties {
        didSet {
            Task.detached(priority: .utility) { [self] in
                await setGlobalGroupsGeometricPropertiesUseCase.execute(value: globalGroupsGeometricProperties)
            }
        }
    }

    /// Global effect properties for groups.
    @Published var globalGroupsEffectProperties: EffectProperties {
        didSet {
            Task.detached(priority: .utility) { [self] in
                await setGlobalGroupsEffectPropertiesUseCase.execute(value: globalGroupsEffectProperties)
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
            Task.detached(priority: .utility) { [self] in
                await setShowForegroundOverlayUseCase.execute(value: showForegroundOverlay)
            }
        }
    }

    // MARK: - Dependencies

    private let getShowGroupsUseCase: GetShowGroupsUseCase
    private let setShowGroupsUseCase: SetShowGroupsUseCase
    private let getGroupsUseCase: GetGroupsUseCase
    private let setGroupsUseCase: SetGroupsUseCase
    private let getMenuBarAppsUseCase: GetMenuBarAppsUseCase
    private let getFeatureFlagsUseCase: GetFeatureFlagsUseCase
    private let getGroupsAppearanceModeUseCase: GetGroupsAppearanceModeUseCase
    private let setGroupsAppearanceModeUseCase: SetGroupsAppearanceModeUseCase
    private let getSpacesAppearanceModeUseCase: GetSpacesAppearanceModeUseCase
    private let getGlobalGroupsColorPropertiesUseCase: GetGlobalGroupsColorPropertiesUseCase
    private let setGlobalGroupsColorPropertiesUseCase: SetGlobalGroupsColorPropertiesUseCase
    private let getGlobalGroupsGeometricPropertiesUseCase: GetGlobalGroupsGeometricPropertiesUseCase
    private let setGlobalGroupsGeometricPropertiesUseCase: SetGlobalGroupsGeometricPropertiesUseCase
    private let getGlobalGroupsEffectPropertiesUseCase: GetGlobalGroupsEffectPropertiesUseCase
    private let setGlobalGroupsEffectPropertiesUseCase: SetGlobalGroupsEffectPropertiesUseCase
    private let getGlobalSpacesColorPropertiesUseCase: GetGlobalSpacesColorPropertiesUseCase
    private let getGlobalSpacesGeometricPropertiesUseCase: GetGlobalSpacesGeometricPropertiesUseCase
    private let getGlobalSpacesEffectPropertiesUseCase: GetGlobalSpacesEffectPropertiesUseCase
    private let getThemeModeUseCase: GetThemeModeUseCase
    private let getThemePresetColorPropertiesUseCase: GetThemePresetColorPropertiesUseCase
    private let getThemePresetGeometricPropertiesUseCase: GetThemePresetGeometricPropertiesUseCase
    private let getThemePresetEffectPropertiesUseCase: GetThemePresetEffectPropertiesUseCase
    private let getMenuBarHeightUseCase: GetMenuBarHeightUseCase
    private let getShowAppleButtonAsSpaceUseCase: GetShowAppleButtonAsSpaceUseCase
    private let getAppleButtonFrameUseCase: GetAppleButtonFrameUseCase
    private let getAppleButtonColorPropertiesUseCase: GetAppleButtonColorPropertiesUseCase
    private let getAppleButtonGeometricPropertiesUseCase: GetAppleButtonGeometricPropertiesUseCase
    private let getAppleButtonEffectPropertiesUseCase: GetAppleButtonEffectPropertiesUseCase
    private let getShowForegroundOverlayUseCase: GetShowForegroundOverlayUseCase
    private let setShowForegroundOverlayUseCase: SetShowForegroundOverlayUseCase

    /// Cancellable subscriptions for Combine publishers.
    private var cancellables: Set<AnyCancellable> = []

    // MARK: - Private Constants

    /// All cases of GroupsAppearanceMode without matchSpaces.
    private static let restrictedGroupsAppearanceMode = GroupsAppearanceMode.allCases
        .filter { $0 != .matchSpaces }

    // MARK: - Initialization

    /// Initializes the groups view model with dependencies.
    /// - Parameters:
    ///   - getShowGroupsUseCase: The use case for getting show groups setting
    ///   - setShowGroupsUseCase: The use case for setting show groups setting
    ///   - getGroupsUseCase: The use case for getting group configuration
    ///   - setGroupsUseCase: The use case for setting group configuration
    ///   - getMenuBarAppsUseCase: The use case for getting menu bar apps
    ///   - getFeatureFlagsUseCase: The use case for getting feature flags
    ///   - getGroupsAppearanceModeUseCase: The use case for getting groups appearance mode
    ///   - setGroupsAppearanceModeUseCase: The use case for setting groups appearance mode
    ///   - getSpacesAppearanceModeUseCase: The use case for getting spaces appearance mode
    ///   - getGlobalGroupsColorPropertiesUseCase: The use case for getting global groups color properties
    ///   - getGlobalSpacesColorPropertiesUseCase: The use case for getting global space color properties
    ///   - getThemeModeUseCase: The use case for getting theme mode
    ///   - getThemePresetColorPropertiesUseCase: The use case for getting theme preset
    ///   - getThemePresetGeometricPropertiesUseCase: The use case for getting theme preset geometric properties
    ///   - getMenuBarHeightUseCase: Use case for getting menu bar height
    ///   - getShowAppleButtonAsSpaceUseCase: Use case for getting show Apple Button as space setting
    ///   - getAppleButtonFrameUseCase: Use case for getting Apple Button frame
    ///   - getAppleButtonColorPropertiesUseCase: Use case for getting Apple Button color properties
    ///   - getAppleButtonGeometricPropertiesUseCase: Use case for getting Apple Button geometric properties
    ///   - getAppleButtonEffectPropertiesUseCase: Use case for getting Apple Button effect properties
    ///   - getShowForegroundOverlayUseCase: Use case for getting show foreground overlay setting
    ///   - setShowForegroundOverlayUseCase: Use case for setting show foreground overlay setting
    init(
        getShowGroupsUseCase: GetShowGroupsUseCase,
        setShowGroupsUseCase: SetShowGroupsUseCase,
        getGroupsUseCase: GetGroupsUseCase,
        setGroupsUseCase: SetGroupsUseCase,
        getMenuBarAppsUseCase: GetMenuBarAppsUseCase,
        getFeatureFlagsUseCase: GetFeatureFlagsUseCase,
        getGroupsAppearanceModeUseCase: GetGroupsAppearanceModeUseCase,
        setGroupsAppearanceModeUseCase: SetGroupsAppearanceModeUseCase,
        getSpacesAppearanceModeUseCase: GetSpacesAppearanceModeUseCase,
        getGlobalGroupsColorPropertiesUseCase: GetGlobalGroupsColorPropertiesUseCase,
        setGlobalGroupsColorPropertiesUseCase: SetGlobalGroupsColorPropertiesUseCase,
        getGlobalGroupsGeometricPropertiesUseCase: GetGlobalGroupsGeometricPropertiesUseCase,
        setGlobalGroupsGeometricPropertiesUseCase: SetGlobalGroupsGeometricPropertiesUseCase,
        getGlobalGroupsEffectPropertiesUseCase: GetGlobalGroupsEffectPropertiesUseCase,
        setGlobalGroupsEffectPropertiesUseCase: SetGlobalGroupsEffectPropertiesUseCase,
        getGlobalSpacesColorPropertiesUseCase: GetGlobalSpacesColorPropertiesUseCase,
        getGlobalSpacesGeometricPropertiesUseCase: GetGlobalSpacesGeometricPropertiesUseCase,
        getGlobalSpacesEffectPropertiesUseCase: GetGlobalSpacesEffectPropertiesUseCase,
        getThemeModeUseCase: GetThemeModeUseCase,
        getThemePresetColorPropertiesUseCase: GetThemePresetColorPropertiesUseCase,
        getThemePresetGeometricPropertiesUseCase: GetThemePresetGeometricPropertiesUseCase,
        getThemePresetEffectPropertiesUseCase: GetThemePresetEffectPropertiesUseCase,
        getMenuBarHeightUseCase: GetMenuBarHeightUseCase,
        getShowAppleButtonAsSpaceUseCase: GetShowAppleButtonAsSpaceUseCase,
        getAppleButtonFrameUseCase: GetAppleButtonFrameUseCase,
        getAppleButtonColorPropertiesUseCase: GetAppleButtonColorPropertiesUseCase,
        getAppleButtonGeometricPropertiesUseCase: GetAppleButtonGeometricPropertiesUseCase,
        getAppleButtonEffectPropertiesUseCase: GetAppleButtonEffectPropertiesUseCase,
        getShowForegroundOverlayUseCase: GetShowForegroundOverlayUseCase,
        setShowForegroundOverlayUseCase: SetShowForegroundOverlayUseCase
    ) {
        self.getShowGroupsUseCase = getShowGroupsUseCase
        self.setShowGroupsUseCase = setShowGroupsUseCase
        self.getGroupsUseCase = getGroupsUseCase
        self.setGroupsUseCase = setGroupsUseCase
        self.getMenuBarAppsUseCase = getMenuBarAppsUseCase
        self.getFeatureFlagsUseCase = getFeatureFlagsUseCase
        self.getGroupsAppearanceModeUseCase = getGroupsAppearanceModeUseCase
        self.setGroupsAppearanceModeUseCase = setGroupsAppearanceModeUseCase
        self.getSpacesAppearanceModeUseCase = getSpacesAppearanceModeUseCase
        self.getGlobalGroupsColorPropertiesUseCase = getGlobalGroupsColorPropertiesUseCase
        self.setGlobalGroupsColorPropertiesUseCase = setGlobalGroupsColorPropertiesUseCase
        self.getGlobalGroupsGeometricPropertiesUseCase = getGlobalGroupsGeometricPropertiesUseCase
        self.setGlobalGroupsGeometricPropertiesUseCase = setGlobalGroupsGeometricPropertiesUseCase
        self.getGlobalGroupsEffectPropertiesUseCase = getGlobalGroupsEffectPropertiesUseCase
        self.setGlobalGroupsEffectPropertiesUseCase = setGlobalGroupsEffectPropertiesUseCase
        self.getGlobalSpacesColorPropertiesUseCase = getGlobalSpacesColorPropertiesUseCase
        self.getGlobalSpacesGeometricPropertiesUseCase = getGlobalSpacesGeometricPropertiesUseCase
        self.getGlobalSpacesEffectPropertiesUseCase = getGlobalSpacesEffectPropertiesUseCase
        self.getThemeModeUseCase = getThemeModeUseCase
        self.getThemePresetColorPropertiesUseCase = getThemePresetColorPropertiesUseCase
        self.getThemePresetGeometricPropertiesUseCase = getThemePresetGeometricPropertiesUseCase
        self.getThemePresetEffectPropertiesUseCase = getThemePresetEffectPropertiesUseCase
        self.getMenuBarHeightUseCase = getMenuBarHeightUseCase
        self.getShowAppleButtonAsSpaceUseCase = getShowAppleButtonAsSpaceUseCase
        self.getAppleButtonFrameUseCase = getAppleButtonFrameUseCase
        self.getAppleButtonColorPropertiesUseCase = getAppleButtonColorPropertiesUseCase
        self.getAppleButtonGeometricPropertiesUseCase = getAppleButtonGeometricPropertiesUseCase
        self.getAppleButtonEffectPropertiesUseCase = getAppleButtonEffectPropertiesUseCase
        self.getShowForegroundOverlayUseCase = getShowForegroundOverlayUseCase
        self.setShowForegroundOverlayUseCase = setShowForegroundOverlayUseCase

        // Initialize with current values
        showGroups = getShowGroupsUseCase.execute().blockingFirst()
        groups = getGroupsUseCase.execute().blockingFirst()
        menuBarApps = getMenuBarAppsUseCase.execute().blockingFirst()
        isGroupsFeatureEnabled = getFeatureFlagsUseCase.execute().blockingFirst().enableGroups
        spacesAppearanceMode = getSpacesAppearanceModeUseCase.execute().blockingFirst()
        groupsAppearanceMode = getGroupsAppearanceModeUseCase.execute().blockingFirst()
        globalGroupsColorProperties = getGlobalGroupsColorPropertiesUseCase.execute().blockingFirst()
        globalGroupsGeometricProperties = getGlobalGroupsGeometricPropertiesUseCase.execute().blockingFirst()
        globalGroupsEffectProperties = getGlobalGroupsEffectPropertiesUseCase.execute().blockingFirst()
        globalSpacesColorProperties = getGlobalSpacesColorPropertiesUseCase.execute().blockingFirst()
        globalSpacesGeometricProperties = getGlobalSpacesGeometricPropertiesUseCase.execute().blockingFirst()
        globalSpacesEffectProperties = getGlobalSpacesEffectPropertiesUseCase.execute().blockingFirst()
        themeMode = getThemeModeUseCase.execute().blockingFirst()
        themePresetColorProperties = getThemePresetColorPropertiesUseCase.execute().blockingFirst()
        themePresetGeometricProperties = getThemePresetGeometricPropertiesUseCase.execute().blockingFirst()
        themePresetEffectProperties = getThemePresetEffectPropertiesUseCase.execute().blockingFirst()
        menuBarHeight = getMenuBarHeightUseCase.execute().blockingFirst()
        showAppleButtonAsSpace = getShowAppleButtonAsSpaceUseCase.execute().blockingFirst()
        appleButtonFrame = getAppleButtonFrameUseCase.execute().blockingFirst()
        appleButtonColorProperties = getAppleButtonColorPropertiesUseCase.execute().blockingFirst()
        appleButtonGeometricProperties = getAppleButtonGeometricPropertiesUseCase.execute().blockingFirst()
        appleButtonEffectProperties = getAppleButtonEffectPropertiesUseCase.execute().blockingFirst()
        showForegroundOverlay = getShowForegroundOverlayUseCase.execute().blockingFirst()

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
        getShowGroupsUseCase.execute()
            .assign(to: \.showGroups, on: self)
            .store(in: &cancellables)

        getGroupsUseCase.execute()
            .assign(to: \.groups, on: self)
            .store(in: &cancellables)

        // Subscribe to menu bar apps changes
        getMenuBarAppsUseCase.execute()
            .assign(to: \.menuBarApps, on: self)
            .store(in: &cancellables)

        // Subscribe to feature flags changes
        getFeatureFlagsUseCase.execute()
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
        getGroupsAppearanceModeUseCase.execute()
            .assign(to: \.groupsAppearanceMode, on: self)
            .store(in: &cancellables)

        // Subscribe to spaces appearance mode changes
        getSpacesAppearanceModeUseCase.execute()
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

        getGlobalGroupsColorPropertiesUseCase.execute()
            .assign(to: \.globalGroupsColorProperties, on: self)
            .store(in: &cancellables)

        getGlobalGroupsGeometricPropertiesUseCase.execute()
            .assign(to: \.globalGroupsGeometricProperties, on: self)
            .store(in: &cancellables)

        getGlobalGroupsEffectPropertiesUseCase.execute()
            .assign(to: \.globalGroupsEffectProperties, on: self)
            .store(in: &cancellables)

        getGlobalSpacesColorPropertiesUseCase.execute()
            .assign(to: \.globalSpacesColorProperties, on: self)
            .store(in: &cancellables)

        getGlobalSpacesGeometricPropertiesUseCase.execute()
            .assign(to: \.globalSpacesGeometricProperties, on: self)
            .store(in: &cancellables)

        getGlobalSpacesEffectPropertiesUseCase.execute()
            .assign(to: \.globalSpacesEffectProperties, on: self)
            .store(in: &cancellables)

        getThemeModeUseCase.execute()
            .assign(to: \.themeMode, on: self)
            .store(in: &cancellables)

        getThemePresetColorPropertiesUseCase.execute()
            .assign(to: \.themePresetColorProperties, on: self)
            .store(in: &cancellables)

        getThemePresetGeometricPropertiesUseCase.execute()
            .assign(to: \.themePresetGeometricProperties, on: self)
            .store(in: &cancellables)

        getThemePresetEffectPropertiesUseCase.execute()
            .assign(to: \.themePresetEffectProperties, on: self)
            .store(in: &cancellables)

        getMenuBarHeightUseCase.execute()
            .assign(to: \.menuBarHeight, on: self)
            .store(in: &cancellables)

        getShowAppleButtonAsSpaceUseCase.execute()
            .assign(to: \.showAppleButtonAsSpace, on: self)
            .store(in: &cancellables)

        getAppleButtonFrameUseCase.execute()
            .assign(to: \.appleButtonFrame, on: self)
            .store(in: &cancellables)

        getAppleButtonColorPropertiesUseCase.execute()
            .assign(to: \.appleButtonColorProperties, on: self)
            .store(in: &cancellables)

        getAppleButtonGeometricPropertiesUseCase.execute()
            .assign(to: \.appleButtonGeometricProperties, on: self)
            .store(in: &cancellables)

        getAppleButtonEffectPropertiesUseCase.execute()
            .assign(to: \.appleButtonEffectProperties, on: self)
            .store(in: &cancellables)

        getShowForegroundOverlayUseCase.execute()
            .sink { [weak self] value in
                if self?.showForegroundOverlay != value {
                    self?.showForegroundOverlay = value
                }
            }
            .store(in: &cancellables)
    }

    /// Setup menu bar apps subscription with change handling
    private func setupMenuBarAppsSubscriptions() {
        getMenuBarAppsUseCase.execute()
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
