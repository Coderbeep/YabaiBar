// Copyright (c) 2025 AeroSpaceBar by Ronen Druker.
// Modifications Copyright (c) 2026 Jakub Kubiak.
// Modified 2026-08-22 by Jakub Kubiak: Injected per-display menu bar visibility.

import AppKit
import Data
import Domain

// Dependency injection container for managing service dependencies.
//
// This class provides a centralized container for managing all service dependencies
// in the application. It uses lazy initialization to ensure services are only created
// when needed and provides a clean interface for accessing dependencies.
// It runs on the main actor for thread safety.

@MainActor
public final class DependencyContainer {
    /// The shared instance of the dependency container.
    public static let shared = DependencyContainer()

    // Private initializer to enforce singleton pattern.

    private init() { }

    // MARK: - Repositories

    /// The spaces gateway for managing yabai interactions.
    ///
    /// This service is lazily initialized and provides access to spaces data
    /// and window management functionality.
    private lazy var spacesGateway: SpacesGateway = YabaiRepository(
        iconCache: iconCache,
        getSpacesColorPropertiesUseCase: makeGetSpacesColorPropertiesUseCase(),
        executablePath: makeGetAeroSpacePathUseCase().execute().blockingFirst()
    )

    /// The configuration gateway for managing application settings.
    ///
    /// This service is lazily initialized and provides access to configuration
    /// settings and user preferences.
    private lazy var configurationGateway: ConfigurationGateway = ConfigurationRepository()

    /// The icon cache gateway for storing application icons.
    ///
    /// This service is lazily initialized and provides cached access to
    /// application icons for improved performance.
    private lazy var iconCache: IconCache = .init()

    /// The system menu bar gateway for capturing wallpaper and tracking menu bar state.
    ///
    /// This gateway is lazily initialized and provides dynamic capture of
    /// the desktop wallpaper and monitoring of menu bar visibility and height.
    private lazy var systemMenuBarGateway: SystemMenuBarGateway = SystemMenuBarRepository(
        getShowGroupsUseCase: makeGetShowGroupsUseCase(),
        getHasAskedForScreenCapturePermissionsUseCase: makeGetHasAskedForScreenCapturePermissionsUseCase(),
        setHasAskedForScreenCapturePermissionsUseCase: makeSetHasAskedForScreenCapturePermissionsUseCase()
    )

    /// The keyboard shortcuts gateway for monitoring keyboard events.
    ///
    /// This gateway is lazily initialized and provides monitoring of
    /// keyboard shortcuts and key press states.
    private lazy var keyboardShortcutsGateway: KeyboardShortcutsGateway = KeyboardShortcutsRepository(
        getQuickHideTriggerKeyUseCase: makeGetQuickHideTriggerKeyUseCase()
    )

    /// The AppViewModel instance.
    private lazy var appViewModel: AppViewModel = .init(
        getQuickHideTriggerKeyPressStateUseCase: makeGetQuickHideTriggerKeyPressStateUseCase(),
        getQuickHideEnabledUseCase: makeGetQuickHideEnabledUseCase(),
        getQuickHideTriggerKeyUseCase: makeGetQuickHideTriggerKeyUseCase()
    )

    /// The SpacesViewModel instance.
    private lazy var spacesViewModel: SpacesViewModel = .init(
        getSpacesUseCase: makeGetSpacesUseCase(),
        setFocusSpaceUseCase: makeSetFocusSpaceUseCase(),
        setFocusWindowUseCase: makeSetFocusWindowUseCase(),
        getAeroSpaceStatusUseCase: makeGetAeroSpaceStatusUseCase(),
        startAeroSpaceUseCase: makeStartAeroSpaceUseCase(),
        getShowWindowTitlesUseCase: makeGetShowWindowTitlesUseCase(),
        setShowWindowTitlesUseCase: makeSetShowWindowTitlesUseCase(),
        getFocusWindowOnClickUseCase: makeGetFocusWindowOnClickUseCase(),
        setFocusWindowOnClickUseCase: makeSetFocusWindowOnClickUseCase(),
        getShowEmptySpacesUseCase: makeGetShowEmptySpacesUseCase(),
        setShowEmptySpacesUseCase: makeSetShowEmptySpacesUseCase(),
        getHiddenSpacesUseCase: makeGetHiddenSpacesUseCase(),
        setHiddenSpacesUseCase: makeSetHiddenSpacesUseCase(),
        getWallpaperUseCase: makeGetWallpaperUseCase(),
        getMenuBarVisibilityUseCase: makeGetMenuBarVisibilityUseCase(),
        getMenuBarVisibilityByDisplayUseCase: makeGetMenuBarVisibilityByDisplayUseCase(),
        getFullscreenDisplayIDsUseCase: makeGetFullscreenDisplayIDsUseCase(),
        getMenuBarHeightUseCase: makeGetMenuBarHeightUseCase(),
        getFeatureFlagsUseCase: makeGetFeatureFlagsUseCase(),
        getSpacesAppearanceModeUseCase: makeGetSpacesAppearanceModeUseCase(),
        setSpacesAppearanceModeUseCase: makeSetSpacesAppearanceModeUseCase(),
        getGlobalSpacesColorPropertiesUseCase: makeGetGlobalSpacesColorPropertiesUseCase(),
        setGlobalSpacesColorPropertiesUseCase: makeSetGlobalSpacesColorPropertiesUseCase(),
        getGlobalSpacesGeometricPropertiesUseCase: makeGetGlobalSpacesGeometricPropertiesUseCase(),
        setGlobalSpacesGeometricPropertiesUseCase: makeSetGlobalSpacesGeometricPropertiesUseCase(),
        getGlobalSpacesEffectPropertiesUseCase: makeGetGlobalSpacesEffectPropertiesUseCase(),
        setGlobalSpacesEffectPropertiesUseCase: makeSetGlobalSpacesEffectPropertiesUseCase(),
        getSpacesColorPropertiesUseCase: makeGetSpacesColorPropertiesUseCase(),
        setSpacesColorPropertiesUseCase: makeSetSpacesColorPropertiesUseCase(),
        getSpacesGeometricPropertiesUseCase: makeGetSpacesGeometricPropertiesUseCase(),
        setSpacesGeometricPropertiesUseCase: makeSetSpacesGeometricPropertiesUseCase(),
        getSpacesEffectPropertiesUseCase: makeGetSpacesEffectPropertiesUseCase(),
        setSpacesEffectPropertiesUseCase: makeSetSpacesEffectPropertiesUseCase(),
        getThemeModeUseCase: makeGetThemeModeUseCase(),
        getThemePresetColorPropertiesUseCase: makeGetThemePresetColorPropertiesUseCase(),
        getThemePresetGeometricPropertiesUseCase: makeGetThemePresetGeometricPropertiesUseCase(),
        setThemePresetGeometricPropertiesUseCase: makeSetThemePresetGeometricPropertiesUseCase(),
        getThemePresetEffectPropertiesUseCase: makeGetThemePresetEffectPropertiesUseCase(),
        setThemePresetEffectPropertiesUseCase: makeSetThemePresetEffectPropertiesUseCase(),
        getShowAppleButtonAsSpaceUseCase: makeGetShowAppleButtonAsSpaceUseCase(),
        setShowAppleButtonAsSpaceUseCase: makeSetShowAppleButtonAsSpaceUseCase(),
        getAppleButtonColorPropertiesUseCase: makeGetAppleButtonColorPropertiesUseCase(),
        setAppleButtonColorPropertiesUseCase: makeSetAppleButtonColorPropertiesUseCase(),
        getAppleButtonGeometricPropertiesUseCase: makeGetAppleButtonGeometricPropertiesUseCase(),
        setAppleButtonGeometricPropertiesUseCase: makeSetAppleButtonGeometricPropertiesUseCase(),
        getAppleButtonEffectPropertiesUseCase: makeGetAppleButtonEffectPropertiesUseCase(),
        setAppleButtonEffectPropertiesUseCase: makeSetAppleButtonEffectPropertiesUseCase(),
        getQuickHideTriggerKeyPressStateUseCase: makeGetQuickHideTriggerKeyPressStateUseCase(),
        getQuickHideEnabledUseCase: makeGetQuickHideEnabledUseCase()
    )

    /// The GroupsViewModel instance.
    private lazy var groupsViewModel: GroupsViewModel = .init(
        getShowGroupsUseCase: makeGetShowGroupsUseCase(),
        setShowGroupsUseCase: makeSetShowGroupsUseCase(),
        getGroupsUseCase: makeGetGroupsUseCase(),
        setGroupsUseCase: makeSetGroupsUseCase(),
        getMenuBarAppsUseCase: makeGetMenuBarAppsUseCase(),
        getFeatureFlagsUseCase: makeGetFeatureFlagsUseCase(),
        getGroupsAppearanceModeUseCase: makeGetGroupsAppearanceModeUseCase(),
        setGroupsAppearanceModeUseCase: makeSetGroupsAppearanceModeUseCase(),
        getSpacesAppearanceModeUseCase: makeGetSpacesAppearanceModeUseCase(),
        getGlobalGroupsColorPropertiesUseCase: makeGetGlobalGroupsColorPropertiesUseCase(),
        setGlobalGroupsColorPropertiesUseCase: makeSetGlobalGroupsColorPropertiesUseCase(),
        getGlobalGroupsGeometricPropertiesUseCase: makeGetGlobalGroupsGeometricPropertiesUseCase(),
        setGlobalGroupsGeometricPropertiesUseCase: makeSetGlobalGroupsGeometricPropertiesUseCase(),
        getGlobalGroupsEffectPropertiesUseCase: makeGetGlobalGroupsEffectPropertiesUseCase(),
        setGlobalGroupsEffectPropertiesUseCase: makeSetGlobalGroupsEffectPropertiesUseCase(),
        getGlobalSpacesColorPropertiesUseCase: makeGetGlobalSpacesColorPropertiesUseCase(),
        getGlobalSpacesGeometricPropertiesUseCase: makeGetGlobalSpacesGeometricPropertiesUseCase(),
        getGlobalSpacesEffectPropertiesUseCase: makeGetGlobalSpacesEffectPropertiesUseCase(),
        getThemeModeUseCase: makeGetThemeModeUseCase(),
        getThemePresetColorPropertiesUseCase: makeGetThemePresetColorPropertiesUseCase(),
        getThemePresetGeometricPropertiesUseCase: makeGetThemePresetGeometricPropertiesUseCase(),
        getThemePresetEffectPropertiesUseCase: makeGetThemePresetEffectPropertiesUseCase(),
        getMenuBarHeightUseCase: makeGetMenuBarHeightUseCase(),
        getShowAppleButtonAsSpaceUseCase: makeGetShowAppleButtonAsSpaceUseCase(),
        getAppleButtonFrameUseCase: makeGetAppleButtonFrameUseCase(),
        getAppleButtonColorPropertiesUseCase: makeGetAppleButtonColorPropertiesUseCase(),
        getAppleButtonGeometricPropertiesUseCase: makeGetAppleButtonGeometricPropertiesUseCase(),
        getAppleButtonEffectPropertiesUseCase: makeGetAppleButtonEffectPropertiesUseCase(),
        getShowForegroundOverlayUseCase: makeGetShowForegroundOverlayUseCase(),
        setShowForegroundOverlayUseCase: makeSetShowForegroundOverlayUseCase()
    )

    /// The feature flags gateway for managing development feature toggles.
    ///
    /// This gateway is only available in debug builds and provides access to
    /// feature flags for controlling experimental and development features.
    private lazy var featureFlagsGateway: FeatureFlagsGateway = LocalFeatureFlagsRepository()

    // MARK: - Public Access

    /// Gets the spaces gateway instance.
    /// - Returns: The spaces gateway protocol implementation
    func getSpacesGateway() -> SpacesGateway {
        spacesGateway
    }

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

    // MARK: - Spaces Use Cases

    /// Creates a new GetSpacesUseCase instance.
    /// - Returns: A new GetSpacesUseCase instance
    func makeGetSpacesUseCase() -> GetSpacesUseCase {
        GetSpacesUseCase(spacesGateway: spacesGateway)
    }

    /// Creates a new SetFocusSpaceUseCase instance.
    /// - Returns: A new SetFocusSpaceUseCase instance
    func makeSetFocusSpaceUseCase() -> SetFocusSpaceUseCase {
        SetFocusSpaceUseCase(spacesGateway: spacesGateway)
    }

    /// Creates a new SetFocusWindowUseCase instance.
    /// - Returns: A new SetFocusWindowUseCase instance
    func makeSetFocusWindowUseCase() -> SetFocusWindowUseCase {
        SetFocusWindowUseCase(spacesGateway: spacesGateway)
    }

    /// Creates a new GetAeroSpaceStatusUseCase instance.
    /// - Returns: A new GetAeroSpaceStatusUseCase instance
    func makeGetAeroSpaceStatusUseCase() -> GetAeroSpaceStatusUseCase {
        GetAeroSpaceStatusUseCase(spacesGateway: spacesGateway)
    }

    /// Creates a new StartAeroSpaceUseCase instance.
    /// - Returns: A new StartAeroSpaceUseCase instance
    func makeStartAeroSpaceUseCase() -> StartAeroSpaceUseCase {
        StartAeroSpaceUseCase(spacesGateway: spacesGateway)
    }

    // MARK: - Wallpaper Use Cases

    /// Creates a new GetWallpaperUseCase instance.
    /// - Returns: A new GetWallpaperUseCase instance
    func makeGetWallpaperUseCase() -> GetWallpaperUseCase {
        GetWallpaperUseCase(systemMenuBarGateway: systemMenuBarGateway)
    }

    /// Creates a new GetMenuBarAppsUseCase instance.
    /// - Returns: A new GetMenuBarAppsUseCase instance
    func makeGetMenuBarAppsUseCase() -> GetMenuBarAppsUseCase {
        GetMenuBarAppsUseCase(systemMenuBarGateway: systemMenuBarGateway)
    }

    // MARK: - Display Use Cases

    /// Creates a new GetFocusWindowOnClickUseCase instance.
    /// - Returns: A new GetFocusWindowOnClickUseCase instance
    func makeGetFocusWindowOnClickUseCase() -> GetFocusWindowOnClickUseCase {
        GetFocusWindowOnClickUseCase(configurationGateway: configurationGateway)
    }

    /// Creates a new SetFocusWindowOnClickUseCase instance.
    /// - Returns: A new SetFocusWindowOnClickUseCase instance
    func makeSetFocusWindowOnClickUseCase() -> SetFocusWindowOnClickUseCase {
        SetFocusWindowOnClickUseCase(configurationGateway: configurationGateway)
    }

    /// Creates a new GetShowEmptySpacesUseCase instance.
    /// - Returns: A new GetShowEmptySpacesUseCase instance
    func makeGetShowEmptySpacesUseCase() -> GetShowEmptySpacesUseCase {
        GetShowEmptySpacesUseCase(configurationGateway: configurationGateway)
    }

    /// Creates a new SetShowEmptySpacesUseCase instance.
    /// - Returns: A new SetShowEmptySpacesUseCase instance
    func makeSetShowEmptySpacesUseCase() -> SetShowEmptySpacesUseCase {
        SetShowEmptySpacesUseCase(configurationGateway: configurationGateway)
    }

    /// Creates a new GetHiddenSpacesUseCase instance.
    /// - Returns: A new GetHiddenSpacesUseCase instance
    func makeGetHiddenSpacesUseCase() -> GetHiddenSpacesUseCase {
        GetHiddenSpacesUseCase(configurationGateway: configurationGateway)
    }

    /// Creates a new SetHiddenSpacesUseCase instance.
    /// - Returns: A new SetHiddenSpacesUseCase instance
    func makeSetHiddenSpacesUseCase() -> SetHiddenSpacesUseCase {
        SetHiddenSpacesUseCase(configurationGateway: configurationGateway)
    }

    // MARK: - Apple Button Use Cases

    /// Creates a new GetShowAppleButtonAsSpaceUseCase instance.
    /// - Returns: A new GetShowAppleButtonAsSpaceUseCase instance
    func makeGetShowAppleButtonAsSpaceUseCase() -> GetShowAppleButtonAsSpaceUseCase {
        GetShowAppleButtonAsSpaceUseCase(configurationGateway: configurationGateway)
    }

    /// Creates a new SetShowAppleButtonAsSpaceUseCase instance.
    /// - Returns: A new SetShowAppleButtonAsSpaceUseCase instance
    func makeSetShowAppleButtonAsSpaceUseCase() -> SetShowAppleButtonAsSpaceUseCase {
        SetShowAppleButtonAsSpaceUseCase(configurationGateway: configurationGateway)
    }

    /// Creates a new GetAppleButtonColorPropertiesUseCase instance.
    /// - Returns: A new GetAppleButtonColorPropertiesUseCase instance
    func makeGetAppleButtonColorPropertiesUseCase() -> GetAppleButtonColorPropertiesUseCase {
        GetAppleButtonColorPropertiesUseCase(configurationGateway: configurationGateway)
    }

    /// Creates a new SetAppleButtonColorPropertiesUseCase instance.
    /// - Returns: A new SetAppleButtonColorPropertiesUseCase instance
    func makeSetAppleButtonColorPropertiesUseCase() -> SetAppleButtonColorPropertiesUseCase {
        SetAppleButtonColorPropertiesUseCase(configurationGateway: configurationGateway)
    }

    /// Creates a new GetAppleButtonGeometricPropertiesUseCase instance.
    /// - Returns: A new GetAppleButtonGeometricPropertiesUseCase instance
    func makeGetAppleButtonGeometricPropertiesUseCase() -> GetAppleButtonGeometricPropertiesUseCase {
        GetAppleButtonGeometricPropertiesUseCase(configurationGateway: configurationGateway)
    }

    /// Creates a new SetAppleButtonGeometricPropertiesUseCase instance.
    /// - Returns: A new SetAppleButtonGeometricPropertiesUseCase instance
    func makeSetAppleButtonGeometricPropertiesUseCase() -> SetAppleButtonGeometricPropertiesUseCase {
        SetAppleButtonGeometricPropertiesUseCase(configurationGateway: configurationGateway)
    }

    /// Creates a new GetAppleButtonEffectPropertiesUseCase instance.
    /// - Returns: A new GetAppleButtonEffectPropertiesUseCase instance
    func makeGetAppleButtonEffectPropertiesUseCase() -> GetAppleButtonEffectPropertiesUseCase {
        GetAppleButtonEffectPropertiesUseCase(configurationGateway: configurationGateway)
    }

    /// Creates a new SetAppleButtonEffectPropertiesUseCase instance.
    /// - Returns: A new SetAppleButtonEffectPropertiesUseCase instance
    func makeSetAppleButtonEffectPropertiesUseCase() -> SetAppleButtonEffectPropertiesUseCase {
        SetAppleButtonEffectPropertiesUseCase(configurationGateway: configurationGateway)
    }

    /// Creates a new GetAppleButtonFrameUseCase instance.
    /// - Returns: A new GetAppleButtonFrameUseCase instance
    func makeGetAppleButtonFrameUseCase() -> GetAppleButtonFrameUseCase {
        GetAppleButtonFrameUseCase(systemMenuBarGateway: systemMenuBarGateway)
    }

    /// Creates a new GetShowGroupsUseCase instance.
    /// - Returns: A new GetShowGroupsUseCase instance
    func makeGetShowGroupsUseCase() -> GetShowGroupsUseCase {
        GetShowGroupsUseCase(configurationGateway: configurationGateway)
    }

    /// Creates a new SetShowGroupsUseCase instance.
    /// - Returns: A new SetShowGroupsUseCase instance
    func makeSetShowGroupsUseCase() -> SetShowGroupsUseCase {
        SetShowGroupsUseCase(configurationGateway: configurationGateway)
    }

    /// Creates a new GetShowForegroundOverlayUseCase instance.
    /// - Returns: A new GetShowForegroundOverlayUseCase instance
    func makeGetShowForegroundOverlayUseCase() -> GetShowForegroundOverlayUseCase {
        GetShowForegroundOverlayUseCase(configurationGateway: configurationGateway)
    }

    /// Creates a new SetShowForegroundOverlayUseCase instance.
    /// - Returns: A new SetShowForegroundOverlayUseCase instance
    func makeSetShowForegroundOverlayUseCase() -> SetShowForegroundOverlayUseCase {
        SetShowForegroundOverlayUseCase(configurationGateway: configurationGateway)
    }

    //////////
    /// Creates a new GetSpacesColorPropertiesUseCase instance.
    /// - Returns: A new GetSpacesColorPropertiesUseCase instance
    func makeGetSpacesColorPropertiesUseCase() -> GetSpacesColorPropertiesUseCase {
        GetSpacesColorPropertiesUseCase(configurationGateway: configurationGateway)
    }

    /// Creates a new SetSpacesColorPropertiesUseCase instance.
    /// - Returns: A new SetSpacesColorPropertiesUseCase instance
    func makeSetSpacesColorPropertiesUseCase() -> SetSpacesColorPropertiesUseCase {
        SetSpacesColorPropertiesUseCase(configurationGateway: configurationGateway)
    }

    /// Creates a new GetSpacesGeometricPropertiesUseCase instance.
    /// - Returns: A new GetSpacesGeometricPropertiesUseCase instance
    func makeGetSpacesGeometricPropertiesUseCase() -> GetSpacesGeometricPropertiesUseCase {
        GetSpacesGeometricPropertiesUseCase(configurationGateway: configurationGateway)
    }

    /// Creates a new SetSpacesGeometricPropertiesUseCase instance.
    /// - Returns: A new SetSpacesGeometricPropertiesUseCase instance
    func makeSetSpacesGeometricPropertiesUseCase() -> SetSpacesGeometricPropertiesUseCase {
        SetSpacesGeometricPropertiesUseCase(configurationGateway: configurationGateway)
    }

    /// Creates a new GetSpacesAppearanceModeUseCase instance.
    /// - Returns: A new GetSpacesAppearanceModeUseCase instance
    func makeGetSpacesAppearanceModeUseCase() -> GetSpacesAppearanceModeUseCase {
        GetSpacesAppearanceModeUseCase(configurationGateway: configurationGateway)
    }

    /// Creates a new SetSpacesAppearanceModeUseCase instance.
    /// - Returns: A new SetSpacesAppearanceModeUseCase instance
    func makeSetSpacesAppearanceModeUseCase() -> SetSpacesAppearanceModeUseCase {
        SetSpacesAppearanceModeUseCase(configurationGateway: configurationGateway)
    }

    /// Creates a new GetGlobalSpacesColorPropertiesUseCase instance.
    /// - Returns: A new GetGlobalSpacesColorPropertiesUseCase instance
    func makeGetGlobalSpacesColorPropertiesUseCase() -> GetGlobalSpacesColorPropertiesUseCase {
        GetGlobalSpacesColorPropertiesUseCase(configurationGateway: configurationGateway)
    }

    /// Creates a new SetGlobalSpacesColorPropertiesUseCase instance.
    /// - Returns: A new SetGlobalSpacesColorPropertiesUseCase instance
    func makeSetGlobalSpacesColorPropertiesUseCase() -> SetGlobalSpacesColorPropertiesUseCase {
        SetGlobalSpacesColorPropertiesUseCase(configurationGateway: configurationGateway)
    }

    /// Creates a new GetGlobalSpacesGeometricPropertiesUseCase instance.
    /// - Returns: A new GetGlobalSpacesGeometricPropertiesUseCase instance
    func makeGetGlobalSpacesGeometricPropertiesUseCase() -> GetGlobalSpacesGeometricPropertiesUseCase {
        GetGlobalSpacesGeometricPropertiesUseCase(configurationGateway: configurationGateway)
    }

    /// Creates a new SetGlobalSpacesGeometricPropertiesUseCase instance.
    /// - Returns: A new SetGlobalSpacesGeometricPropertiesUseCase instance
    func makeSetGlobalSpacesGeometricPropertiesUseCase() -> SetGlobalSpacesGeometricPropertiesUseCase {
        SetGlobalSpacesGeometricPropertiesUseCase(configurationGateway: configurationGateway)
    }

    /// Creates a new GetSpacesEffectPropertiesUseCase instance.
    /// - Returns: A new GetSpacesEffectPropertiesUseCase instance
    func makeGetSpacesEffectPropertiesUseCase() -> GetSpacesEffectPropertiesUseCase {
        GetSpacesEffectPropertiesUseCase(configurationGateway: configurationGateway)
    }

    /// Creates a new SetSpacesEffectPropertiesUseCase instance.
    /// - Returns: A new SetSpacesEffectPropertiesUseCase instance
    func makeSetSpacesEffectPropertiesUseCase() -> SetSpacesEffectPropertiesUseCase {
        SetSpacesEffectPropertiesUseCase(configurationGateway: configurationGateway)
    }

    /// Creates a new GetGlobalSpacesEffectPropertiesUseCase instance.
    /// - Returns: A new GetGlobalSpacesEffectPropertiesUseCase instance
    func makeGetGlobalSpacesEffectPropertiesUseCase() -> GetGlobalSpacesEffectPropertiesUseCase {
        GetGlobalSpacesEffectPropertiesUseCase(configurationGateway: configurationGateway)
    }

    /// Creates a new SetGlobalSpacesEffectPropertiesUseCase instance.
    /// - Returns: A new SetGlobalSpacesEffectPropertiesUseCase instance
    func makeSetGlobalSpacesEffectPropertiesUseCase() -> SetGlobalSpacesEffectPropertiesUseCase {
        SetGlobalSpacesEffectPropertiesUseCase(configurationGateway: configurationGateway)
    }

    /// Creates a new GetGroupsUseCase instance.
    /// - Returns: A new GetGroupsUseCase instance
    func makeGetGroupsUseCase() -> GetGroupsUseCase {
        GetGroupsUseCase(configurationGateway: configurationGateway)
    }

    /// Creates a new SetGroupsUseCase instance.
    /// - Returns: A new SetGroupsUseCase instance
    func makeSetGroupsUseCase() -> SetGroupsUseCase {
        SetGroupsUseCase(configurationGateway: configurationGateway)
    }

    /// Creates a new GetGroupsAppearanceModeUseCase instance.
    /// - Returns: A new GetGroupsAppearanceModeUseCase instance
    func makeGetGroupsAppearanceModeUseCase() -> GetGroupsAppearanceModeUseCase {
        GetGroupsAppearanceModeUseCase(configurationGateway: configurationGateway)
    }

    /// Creates a new SetGroupsAppearanceModeUseCase instance.
    /// - Returns: A new SetGroupsAppearanceModeUseCase instance
    func makeSetGroupsAppearanceModeUseCase() -> SetGroupsAppearanceModeUseCase {
        SetGroupsAppearanceModeUseCase(configurationGateway: configurationGateway)
    }

    /// Creates a new GetGlobalGroupsColorPropertiesUseCase instance.
    /// - Returns: A new GetGlobalGroupsColorPropertiesUseCase instance
    func makeGetGlobalGroupsColorPropertiesUseCase() -> GetGlobalGroupsColorPropertiesUseCase {
        GetGlobalGroupsColorPropertiesUseCase(configurationGateway: configurationGateway)
    }

    /// Creates a new SetGlobalGroupsColorPropertiesUseCase instance.
    /// - Returns: A new SetGlobalGroupsColorPropertiesUseCase instance
    func makeSetGlobalGroupsColorPropertiesUseCase() -> SetGlobalGroupsColorPropertiesUseCase {
        SetGlobalGroupsColorPropertiesUseCase(configurationGateway: configurationGateway)
    }

    /// Creates a new GetGlobalGroupsGeometricPropertiesUseCase instance.
    /// - Returns: A new GetGlobalGroupsGeometricPropertiesUseCase instance
    func makeGetGlobalGroupsGeometricPropertiesUseCase() -> GetGlobalGroupsGeometricPropertiesUseCase {
        GetGlobalGroupsGeometricPropertiesUseCase(configurationGateway: configurationGateway)
    }

    /// Creates a new SetGlobalGroupsGeometricPropertiesUseCase instance.
    /// - Returns: A new SetGlobalGroupsGeometricPropertiesUseCase instance
    func makeSetGlobalGroupsGeometricPropertiesUseCase() -> SetGlobalGroupsGeometricPropertiesUseCase {
        SetGlobalGroupsGeometricPropertiesUseCase(configurationGateway: configurationGateway)
    }

    /// Creates a new GetGlobalGroupsEffectPropertiesUseCase instance.
    /// - Returns: A new GetGlobalGroupsEffectPropertiesUseCase instance
    func makeGetGlobalGroupsEffectPropertiesUseCase() -> GetGlobalGroupsEffectPropertiesUseCase {
        GetGlobalGroupsEffectPropertiesUseCase(configurationGateway: configurationGateway)
    }

    /// Creates a new SetGlobalGroupsEffectPropertiesUseCase instance.
    /// - Returns: A new SetGlobalGroupsEffectPropertiesUseCase instance
    func makeSetGlobalGroupsEffectPropertiesUseCase() -> SetGlobalGroupsEffectPropertiesUseCase {
        SetGlobalGroupsEffectPropertiesUseCase(configurationGateway: configurationGateway)
    }

    /// Creates a new GetThemeModeUseCase instance.
    /// - Returns: A new GetThemeModeUseCase instance
    func makeGetThemeModeUseCase() -> GetThemeModeUseCase {
        GetThemeModeUseCase(configurationGateway: configurationGateway)
    }

    /// Creates a new GetThemePresetColorPropertiesUseCase instance.
    /// - Returns: A new GetThemePresetColorPropertiesUseCase instance
    func makeGetThemePresetColorPropertiesUseCase() -> GetThemePresetColorPropertiesUseCase {
        GetThemePresetColorPropertiesUseCase(configurationGateway: configurationGateway)
    }

    /// Creates a new GetThemePresetGeometricPropertiesUseCase instance.
    /// - Returns: A new GetThemePresetGeometricPropertiesUseCase instance
    func makeGetThemePresetGeometricPropertiesUseCase() -> GetThemePresetGeometricPropertiesUseCase {
        GetThemePresetGeometricPropertiesUseCase(configurationGateway: configurationGateway)
    }

    /// Creates a new SetThemePresetGeometricPropertiesUseCase instance.
    /// - Returns: A new SetThemePresetGeometricPropertiesUseCase instance
    func makeSetThemePresetGeometricPropertiesUseCase() -> SetThemePresetGeometricPropertiesUseCase {
        SetThemePresetGeometricPropertiesUseCase(configurationGateway: configurationGateway)
    }

    /// Creates a new GetThemePresetEffectPropertiesUseCase instance.
    /// - Returns: A new GetThemePresetEffectPropertiesUseCase instance
    func makeGetThemePresetEffectPropertiesUseCase() -> GetThemePresetEffectPropertiesUseCase {
        GetThemePresetEffectPropertiesUseCase(configurationGateway: configurationGateway)
    }

    /// Creates a new SetThemePresetEffectPropertiesUseCase instance.
    /// - Returns: A new SetThemePresetEffectPropertiesUseCase instance
    func makeSetThemePresetEffectPropertiesUseCase() -> SetThemePresetEffectPropertiesUseCase {
        SetThemePresetEffectPropertiesUseCase(configurationGateway: configurationGateway)
    }

    // MARK: - AeroSpace Use Cases

    /// Creates a new GetAeroSpacePathUseCase instance.
    /// - Returns: A new GetAeroSpacePathUseCase instance
    func makeGetAeroSpacePathUseCase() -> GetAeroSpacePathUseCase {
        GetAeroSpacePathUseCase(configurationGateway: configurationGateway)
    }

    /// Creates a new GetHasAskedForScreenCapturePermissionsUseCase instance.
    /// - Returns: A new GetHasAskedForScreenCapturePermissionsUseCase instance
    func makeGetHasAskedForScreenCapturePermissionsUseCase() -> GetHasAskedForScreenCapturePermissionsUseCase {
        GetHasAskedForScreenCapturePermissionsUseCase(configurationGateway: configurationGateway)
    }

    /// Creates a new SetHasAskedForScreenCapturePermissionsUseCase instance.
    /// - Returns: A new SetHasAskedForScreenCapturePermissionsUseCase instance
    func makeSetHasAskedForScreenCapturePermissionsUseCase() -> SetHasAskedForScreenCapturePermissionsUseCase {
        SetHasAskedForScreenCapturePermissionsUseCase(configurationGateway: configurationGateway)
    }

    // MARK: - System Use Cases

    /// Creates a new GetShowWindowTitlesUseCase instance.
    /// - Returns: A new GetShowWindowTitlesUseCase instance
    func makeGetShowWindowTitlesUseCase() -> GetShowWindowTitlesUseCase {
        GetShowWindowTitlesUseCase(configurationGateway: configurationGateway)
    }

    /// Creates a new SetShowWindowTitlesUseCase instance.
    /// - Returns: A new SetShowWindowTitlesUseCase instance
    func makeSetShowWindowTitlesUseCase() -> SetShowWindowTitlesUseCase {
        SetShowWindowTitlesUseCase(configurationGateway: configurationGateway)
    }

    // MARK: - UI Configuration Use Cases

    /// Creates a new GetMenuBarHeightUseCase instance.
    /// - Returns: A new GetMenuBarHeightUseCase instance
    func makeGetMenuBarHeightUseCase() -> GetMenuBarHeightUseCase {
        GetMenuBarHeightUseCase(systemMenuBarGateway: systemMenuBarGateway)
    }

    // MARK: - System State Use Cases

    /// Creates a new GetMenuBarVisibilityUseCase instance.
    /// - Returns: A new GetMenuBarVisibilityUseCase instance
    func makeGetMenuBarVisibilityUseCase() -> GetMenuBarVisibilityUseCase {
        GetMenuBarVisibilityUseCase(systemMenuBarGateway: systemMenuBarGateway)
    }

    /// Creates a use case for per-display AeroSpaceBar visibility.
    func makeGetMenuBarVisibilityByDisplayUseCase() -> GetMenuBarVisibilityByDisplayUseCase {
        GetMenuBarVisibilityByDisplayUseCase(systemMenuBarGateway: systemMenuBarGateway)
    }

    /// Creates a use case for confirmed native-fullscreen displays.
    func makeGetFullscreenDisplayIDsUseCase() -> GetFullscreenDisplayIDsUseCase {
        GetFullscreenDisplayIDsUseCase(systemMenuBarGateway: systemMenuBarGateway)
    }

    // MARK: - Quick Hide Use Cases

    /// Creates a new GetQuickHideEnabledUseCase instance.
    /// - Returns: A new GetQuickHideEnabledUseCase instance
    func makeGetQuickHideEnabledUseCase() -> GetQuickHideEnabledUseCase {
        GetQuickHideEnabledUseCase(configurationGateway: configurationGateway)
    }

    /// Creates a new GetQuickHideTriggerKeyUseCase instance.
    /// - Returns: A new GetQuickHideTriggerKeyUseCase instance
    func makeGetQuickHideTriggerKeyUseCase() -> GetQuickHideTriggerKeyUseCase {
        GetQuickHideTriggerKeyUseCase(configurationGateway: configurationGateway)
    }

    // MARK: - Keyboard Shortcuts Use Cases

    /// Creates a new GetQuickHideTriggerKeyPressStateUseCase instance.
    /// - Returns: A new GetQuickHideTriggerKeyPressStateUseCase instance
    func makeGetQuickHideTriggerKeyPressStateUseCase() -> GetQuickHideTriggerKeyPressStateUseCase {
        GetQuickHideTriggerKeyPressStateUseCase(keyboardShortcutsGateway: keyboardShortcutsGateway)
    }

    // MARK: - Feature Flags Use Cases

    /// Creates a new GetFeatureFlagsUseCase instance.
    /// - Returns: A new GetFeatureFlagsUseCase instance
    func makeGetFeatureFlagsUseCase() -> GetFeatureFlagsUseCase {
        GetFeatureFlagsUseCase(gateway: featureFlagsGateway)
    }
}
