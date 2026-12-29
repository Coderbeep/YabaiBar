// Copyright (c) 2026 AeroSpaceBar by Ronen Druker.

import AppKit
import Combine
@testable import Domain
import Nimble
@testable import Presentation
import XCTest

/// Tests for GroupsViewModel.
///
/// These tests verify groups configuration management including:
/// - Group CRUD operations
/// - Menu bar app integration
/// - Appearance mode management
/// - Visual properties configuration
@MainActor
final class GroupsViewModelTests: XCTestCase {
    private var viewModel: GroupsViewModel?
    private var cancellables: Set<AnyCancellable>?

    // Mock gateways
    private var mockConfigurationGateway: MockConfigurationGateway?
    private var mockSystemMenuBarGateway: MockSystemMenuBarGateway?
    private var mockFeatureFlagsGateway: MockFeatureFlagsGateway?

    override func setUp() async throws {
        try await super.setUp()
        cancellables = Set<AnyCancellable>()

        // Initialize mock gateways
        mockConfigurationGateway = MockConfigurationGateway()
        mockSystemMenuBarGateway = MockSystemMenuBarGateway()
        mockFeatureFlagsGateway = MockFeatureFlagsGateway(flags: FeatureFlags.defaultFlags())

        guard
            let mockConfigurationGateway,
            let mockSystemMenuBarGateway,
            let mockFeatureFlagsGateway
        else {
            XCTFail("Mock gateways should be initialized")
            return
        }

        viewModel = GroupsViewModel(
            configurationGateway: mockConfigurationGateway,
            systemMenuBarGateway: mockSystemMenuBarGateway,
            featureFlagsGateway: mockFeatureFlagsGateway
        )
    }

    // MARK: - Initialization Tests

    func testInitialization() {
        guard let viewModel else {
            fail("ViewModel not initialized")
            return
        }

        expect(viewModel.showGroups) == true
        expect(viewModel.groups) == Group.singleGroup
        expect(viewModel.isGroupsFeatureEnabled) == true
    }

    // MARK: - Show Groups Tests

    func testShowGroupsUpdates() async {
        guard let mockConfigurationGateway else {
            XCTFail("Mock configuration gateway should be initialized")
            return
        }

        guard let viewModel else {
            XCTFail("ViewModel should be initialized")
            return
        }

        viewModel.showGroups = false
        try? await Task.sleep(for: .milliseconds(100))
        expect(mockConfigurationGateway.lastShowGroups) == false
    }

    // MARK: - Groups Configuration Tests

    func testGroupsUpdates() async {
        guard let mockConfigurationGateway else {
            XCTFail("Mock configuration gateway should be initialized")
            return
        }

        guard let viewModel else {
            XCTFail("ViewModel should be initialized")
            return
        }

        let newGroups = [
            Group(
                id: 1,
                startIndex: 1,
                endIndex: 5,
                colorProperties: ConfigurationDefaults.groupsGlobalColorProperties,
                geometricProperties: GeometricProperties(),
                effectProperties: EffectProperties()
            )
        ]
        viewModel.groups = newGroups
        try? await Task.sleep(for: .milliseconds(100))
        expect(mockConfigurationGateway.lastGroups.count) == 1
    }

    // MARK: - Appearance Mode Tests

    func testGroupsAppearanceModeUpdates() async {
        guard let mockConfigurationGateway else {
            XCTFail("Mock configuration gateway should be initialized")
            return
        }

        guard let viewModel else {
            XCTFail("ViewModel should be initialized")
            return
        }

        viewModel.groupsAppearanceMode = .allGroups
        try? await Task.sleep(for: .milliseconds(100))
        expect(mockConfigurationGateway.lastGroupsAppearanceMode) == .allGroups
    }

    func testMenuBarAppsChange_ToEmpty_ShouldNotRemoveGroups() async {
        guard let mockSystemMenuBarGateway, let mockConfigurationGateway else {
            XCTFail("Mock gateways should be initialized")
            return
        }

        guard let viewModel else {
            XCTFail("ViewModel should be initialized")
            return
        }

        // Given: Initial apps and groups are set
        let app1 = MenuBarApp(id: "1", frame: .zero)
        let app2 = MenuBarApp(id: "2", frame: .zero)
        mockSystemMenuBarGateway.setMenuBarApps([app1, app2])

        // Wait for apps update
        try? await Task.sleep(for: .milliseconds(100))

        let initialGroups = [
            Group(
                id: 1,
                startIndex: 1,
                endIndex: 2,
                colorProperties: ConfigurationDefaults.groupsGlobalColorProperties,
                geometricProperties: GeometricProperties(),
                effectProperties: EffectProperties()
            )
        ]
        viewModel.groups = initialGroups

        // Wait for initial update to propagate
        try? await Task.sleep(for: .milliseconds(100))
        expect(mockConfigurationGateway.lastGroups.count) == 1

        // When: Menu bar apps become empty (simulating transient state)
        mockSystemMenuBarGateway.setMenuBarApps([])

        // Wait for update to propagate
        try? await Task.sleep(for: .milliseconds(100))

        // Then: Groups should NOT be removed/cleared
        // The bug is that they ARE cleared, so this assertion should fail before the fix
        expect(viewModel.groups.isEmpty) == false
        expect(mockConfigurationGateway.lastGroups.isEmpty) == false
    }
}

// MARK: - Mock Gateways
