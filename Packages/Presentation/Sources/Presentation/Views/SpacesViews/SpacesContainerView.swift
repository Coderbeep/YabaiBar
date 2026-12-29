// Copyright (c) 2025 AeroSpaceBar by Ronen Druker.
// Modifications Copyright (c) 2026 Jakub Kubiak.
// Modified 2026-08-22 by Jakub Kubiak: Separated numeric and named workspaces visually.

import Domain
import SwiftUI

/// A container view that displays all spaces in a horizontal layout.
///
/// This view manages the layout of individual SpaceView instances,
/// providing consistent spacing and organization for all spaces.
struct SpacesContainerView: View {
    /// The spaces to display.
    let spaces: [Space]

    /// Presentation-only workspace titles keyed by the real AeroSpace workspace ID.
    let workspaceDisplayTitles: [String: String]

    /// Whether window titles should be displayed.
    let showWindowTitles: Bool

    /// Whether window clicking functionality is enabled.
    let focusWindowOnClick: Bool

    /// The appearance mode for spaces color properties.
    let appearanceMode: SpacesAppearanceMode

    /// The global color properties (used when appearanceMode is .allSpaces).
    let globalColorProperties: ColorProperties

    /// The global geometric properties
    let globalGeometricProperties: GeometricProperties

    /// The global effect properties
    let globalEffectProperties: EffectProperties

    /// The theme mode for visual customization.
    let themeMode: ThemeMode

    /// The selected theme preset.
    let themePresetColorProperties: ThemePresetColorProperties

    /// The geometric properties for theme preset elements.
    let themePresetGeometricProperties: GeometricProperties

    /// The effect properties for theme preset elements.
    let themePresetEffectProperties: EffectProperties

    /// Callback invoked when the user wants to switch to a space.
    /// - Parameters:
    ///   - space: The space to switch to
    ///   - needWindowFocus: Whether to focus a window after switching
    let onSwitchToSpace: (Space, Bool) -> Void

    /// Callback invoked when the user wants to switch to a window.
    /// - Parameter window: The window to switch to
    let onSwitchToWindow: (Domain.Window) -> Void

    // MARK: - Body

    /// The body of the spaces container view.
    /// - Returns: A horizontal stack containing all space views with proper parameters
    var body: some View {
        HStack(spacing: -ConfigurationDefaults.widgetSpacing - (spacingGeometricProperties.borderWidth * 2)) {
            ForEach(Array(spaces.enumerated()), id: \.element.id) { item in
                if item.offset == namedWorkspaceBoundaryIndex {
                    namedWorkspacesSeparator
                }

                SpaceView(
                    space: item.element,
                    displayTitle: workspaceDisplayTitles[item.element.id] ?? item.element.title,
                    showWindowTitles: showWindowTitles,
                    focusWindowOnClick: focusWindowOnClick,
                    appearanceMode: appearanceMode,
                    globalColorProperties: globalColorProperties,
                    globalGeometricProperties: globalGeometricProperties,
                    globalEffectProperties: globalEffectProperties,
                    themeMode: themeMode,
                    themePresetColorProperties: themePresetColorProperties,
                    themePresetGeometricProperties: themePresetGeometricProperties,
                    themePresetEffectProperties: themePresetEffectProperties,
                    onSwitchToSpace: onSwitchToSpace,
                    onSwitchToWindow: onSwitchToWindow
                )
                .tag("space-\(item.element.id)")
            }
        }
        .padding(.leading, -(ConfigurationDefaults.widgetSpacing + spacingGeometricProperties.borderWidth))
        .tag("spaces-container")
    }

    // MARK: - Helper Methods

    /// The index of the first named workspace that follows numeric workspaces.
    private var namedWorkspaceBoundaryIndex: Int? {
        guard
            let firstNamedIndex = spaces.firstIndex(where: { Int($0.id) == nil }),
            firstNamedIndex > spaces.startIndex,
            spaces[..<firstNamedIndex].allSatisfy({ Int($0.id) != nil })
        else {
            return nil
        }

        return firstNamedIndex
    }

    /// A subtle divider between numeric and named workspaces.
    private var namedWorkspacesSeparator: some View {
        RoundedRectangle(cornerRadius: 0.5, style: .continuous)
            .fill(separatorColor.opacity(0.45))
            .frame(width: 1, height: 18)
            .padding(
                .horizontal,
                ConfigurationDefaults.widgetSpacing + (spacingGeometricProperties.borderWidth * 2) + 4
            )
            .accessibilityHidden(true)
            .allowsHitTesting(false)
            .tag("named-workspaces-separator")
    }

    /// The separator color for the current theme and appearance mode.
    private var separatorColor: Color {
        switch themeMode {
        case .preset:
            themePresetColorProperties.colorProperties.foregroundColor

        case .glass,
             .custom:
            switch appearanceMode {
            case .allSpaces:
                globalColorProperties.foregroundColor

            case .perSpace:
                spaces.first(where: \.isFocused)?.colorProperties.foregroundColor ??
                    globalColorProperties.foregroundColor
            }
        }
    }

    /// Returns the geometric properties to use for spacing calculations.
    /// Uses global configuration when in .allSpaces mode, or the focused space's configuration in .perSpace mode.
    private var spacingGeometricProperties: GeometricProperties {
        switch themeMode {
        case .preset: themePresetGeometricProperties

        case .glass,
             .custom:
            switch appearanceMode {
            case .allSpaces: globalGeometricProperties

            case .perSpace:
                spaces.first(where: \.isFocused)?.geometricProperties ?? ConfigurationDefaults
                    .spaceGeometricProperties
            }
        }
    }
}

/// Creates monitor-local numeric labels without changing AeroSpace workspace IDs.
/// Named workspaces keep their original names and numeric labels are stable even
/// when some spaces are hidden from the bar.
internal enum WorkspaceDisplayTitleProvider {
    internal static func titles(for spaces: [Space]) -> [String: String] {
        let numericSpaces = spaces.compactMap { space -> (space: Space, numericID: Int)? in
            guard let numericID = Int(space.id) else { return nil }
            return (space, numericID)
        }
        .sorted { lhs, rhs in
            if lhs.numericID == rhs.numericID {
                return lhs.space.id < rhs.space.id
            }
            return lhs.numericID < rhs.numericID
        }

        var titles = Dictionary(uniqueKeysWithValues: spaces.map { ($0.id, $0.title) })
        for (index, item) in numericSpaces.enumerated() {
            titles[item.space.id] = String(index + 1)
        }
        return titles
    }
}

#Preview {
    let spaces = [
        Space(id: "1", isFocused: true, windows: []),
        Space(id: "2", isFocused: false, windows: []),
        Space(id: "3", isFocused: false, windows: [])
    ]

    SpacesContainerView(
        spaces: spaces,
        workspaceDisplayTitles: WorkspaceDisplayTitleProvider.titles(for: spaces),
        showWindowTitles: true,
        focusWindowOnClick: true,
        appearanceMode: .allSpaces,
        globalColorProperties: ColorProperties(
            backgroundTintColor: .blue,
            borderTintColor: .white,
            foregroundColor: .primary
        ),
        globalGeometricProperties: GeometricProperties(
            cornerRadius: 14.0,
            borderWidth: 2.0
        ),
        globalEffectProperties: ConfigurationDefaults.spaceEffectProperties,
        themeMode: .custom,
        themePresetColorProperties: .catppuccinMocha,
        themePresetGeometricProperties: ConfigurationDefaults.themePresetGeometricProperties,
        themePresetEffectProperties: ConfigurationDefaults.themePresetEffectProperties,
        onSwitchToSpace: { _, _ in },
        onSwitchToWindow: { _ in }
    )
    .padding()
}
