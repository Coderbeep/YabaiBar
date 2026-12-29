// Copyright (c) 2025 AeroSpaceBar by Ronen Druker.

import Combine
import Domain

/// ViewModel for managing app-level state and interactions.
///
/// This ViewModel manages app-level state that spans across multiple views,
/// including keyboard shortcuts and global UI state. It runs on the main actor
/// and uses Combine for reactive updates.
@MainActor
public final class AppViewModel: ObservableObject {
    /// Whether the Quick Hide trigger key is currently being held.
    @Published public private(set) var isQuickHideTriggerKeyPressed: Bool

    /// Whether the Quick Hide feature is enabled.
    @Published public private(set) var isQuickHideEnabled: Bool

    /// The currently configured Quick Hide trigger key.
    @Published public private(set) var quickHideTriggerKey: QuickHideTriggerKey

    /// The glyph symbol name for the menu bar icon when the trigger key is active.
    ///
    /// Returns the glyph image name matching the current trigger key when Quick Hide
    /// is enabled and the key is pressed, or the default icon should be used.
    public var activeMenuBarGlyphSymbolName: String {
        guard isQuickHideEnabled, isQuickHideTriggerKeyPressed else { return "AppGlyph" }

        return quickHideTriggerKey.glyphSymbol
    }

    private let configurationGateway: ConfigurationGateway
    private let keyboardShortcutsGateway: KeyboardShortcutsGateway

    init(
        configurationGateway: ConfigurationGateway,
        keyboardShortcutsGateway: KeyboardShortcutsGateway
    ) {
        self.configurationGateway = configurationGateway
        self.keyboardShortcutsGateway = keyboardShortcutsGateway

        // Load initial values from the current gateway state
        isQuickHideTriggerKeyPressed = keyboardShortcutsGateway.quickHideTriggerKeyPressStatePublisher.blockingFirst()
        isQuickHideEnabled = configurationGateway.quickHideEnabledPublisher.blockingFirst()
        quickHideTriggerKey = configurationGateway.quickHideTriggerKeyPublisher.blockingFirst()

        setupReactiveSubscriptions()
    }

    // MARK: - Private Methods

    /// Sets up reactive bindings for state changes.
    ///
    /// This method establishes Combine subscriptions to monitor changes
    /// in Quick Hide trigger key press state, enabled state, and trigger key setting.
    private func setupReactiveSubscriptions() {
        keyboardShortcutsGateway.quickHideTriggerKeyPressStatePublisher
            .assign(to: &$isQuickHideTriggerKeyPressed)

        configurationGateway.quickHideEnabledPublisher
            .assign(to: &$isQuickHideEnabled)

        configurationGateway.quickHideTriggerKeyPublisher
            .assign(to: &$quickHideTriggerKey)
    }
}
