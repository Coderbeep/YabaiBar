// Copyright (c) 2026 AeroSpaceBar by Ronen Druker.

import AppKit
import Combine
@testable import Domain
import Nimble
@testable import Presentation
import XCTest

/// Tests for SpacesViewModel.
///
/// These tests verify spaces management including:
/// - yabai integration and status
/// - Space and window operations
/// - Visual properties management
/// - Wallpaper and menu bar visibility
@MainActor
final class SpacesViewModelTests: XCTestCase {
    private var viewModel: SpacesViewModel?
    private var cancellables: Set<AnyCancellable>?

    // Mock gateways
    private var mockSpacesGateway: MockSpacesGateway?
    private var mockSystemMenuBarGateway: MockSystemMenuBarGateway?
    private var mockConfigurationGateway: MockConfigurationGateway?
    private var mockKeyboardShortcutsGateway: MockKeyboardShortcutsGateway?

    override func setUp() async throws {
        try await super.setUp()
        cancellables = Set<AnyCancellable>()

        // Initialize mock gateways
        mockSpacesGateway = MockSpacesGateway(spaces: [], isYabaiRunning: true)
        mockSystemMenuBarGateway = MockSystemMenuBarGateway(
            menuBarHeight: 39.0,
            menuBarVisibility: true,
            wallpaper: nil
        )
        mockConfigurationGateway = MockConfigurationGateway()
        mockConfigurationGateway?.setShowEmptySpaces(false)
        mockKeyboardShortcutsGateway = MockKeyboardShortcutsGateway()

        guard
            let mockSpacesGateway,
            let mockConfigurationGateway,
            let mockSystemMenuBarGateway,
            let mockKeyboardShortcutsGateway
        else {
            XCTFail("Mock gateways should be initialized")
            return
        }

        viewModel = SpacesViewModel(
            spacesGateway: mockSpacesGateway,
            configurationGateway: mockConfigurationGateway,
            systemMenuBarGateway: mockSystemMenuBarGateway,
            keyboardShortcutsGateway: mockKeyboardShortcutsGateway,
            featureFlagsGateway: MockFeatureFlagsGateway(flags: .defaultFlags())
        )
    }

    // MARK: - Initialization Tests

    func testInitialization() {
        guard let viewModel else {
            XCTFail("ViewModel should be initialized")
            return
        }

        expect(viewModel.isYabaiRunning) == true
        expect(viewModel.allSpaces.isEmpty) == true
        expect(viewModel.isMenuBarVisible) == true
        expect(viewModel.fullscreenDisplayIDs.isEmpty) == true
    }

    func testFullscreenDisplayStateUpdatesIndependentlyFromMenuBarVisibility() {
        guard let viewModel, let mockSystemMenuBarGateway else {
            XCTFail("ViewModel and gateway should be initialized")
            return
        }

        mockSystemMenuBarGateway.setMenuBarVisibilityByDisplay([42: true])
        mockSystemMenuBarGateway.setFullscreenDisplayIDs([42])

        expect(viewModel.menuBarVisibilityByDisplay[42]) == true
        expect(viewModel.fullscreenDisplayIDs) == [42]
    }

    // MARK: - yabai Status Tests

    func testYabaiStatusUpdates() {
        guard let mockSpacesGateway else {
            XCTFail("Mock spaces gateway should be initialized")
            return
        }

        guard let viewModel else {
            XCTFail("ViewModel should be initialized")
            return
        }

        mockSpacesGateway.setYabaiRunning(false)
        expect(viewModel.isYabaiRunning) == false
        mockSpacesGateway.setYabaiRunning(true)
        expect(viewModel.isYabaiRunning) == true
    }

    // MARK: - Spaces Updates Tests

    func testSpacesUpdates() {
        guard let mockSpacesGateway else {
            XCTFail("Mock spaces gateway should be initialized")
            return
        }

        guard let viewModel else {
            XCTFail("ViewModel should be initialized")
            return
        }

        let testSpaces = [
            Space(id: "1", isFocused: true, windows: [])
        ]
        mockSpacesGateway.setSpaces(testSpaces)
        RunLoop.main.run(until: Date().addingTimeInterval(0.1))
        expect(viewModel.allSpaces.count) == 1
    }

    // MARK: - Focus Operations Tests

    func testFocusSpace() async throws {
        let model = try XCTUnwrap(viewModel)
        model.switchToSpace(Space(id: "3", isFocused: false, windows: []))
        await expect(self.mockSpacesGateway?.lastFocusSpaceId).toEventually(equal(3))
    }

    func testFocusWindow() async throws {
        let model = try XCTUnwrap(viewModel)
        model.switchToWindow(Domain.Window(id: 42, title: "Test", appName: nil, workspace: "3"))
        await expect(self.mockSpacesGateway?.lastFocusWindowId).toEventually(equal(42))
    }

    // MARK: - Wallpaper Tests

    func testWallpaperUpdates() {
        guard let mockSystemMenuBarGateway else {
            XCTFail("Mock system menu bar gateway should be initialized")
            return
        }

        guard let viewModel else {
            XCTFail("ViewModel should be initialized")
            return
        }

        let testImage = NSImage(size: NSSize(width: 100, height: 100))
        mockSystemMenuBarGateway.setWallpaper(testImage)
        RunLoop.main.run(until: Date().addingTimeInterval(0.1))
        expect(viewModel.wallpapersByDisplay[CGMainDisplayID()]).toNot(beNil())
    }
}

// MARK: - Mock Gateways

/// Mock implementation of SpacesGateway for testing.
@MainActor
private final class MockSpacesGateway: SpacesGateway {
    private let spacesSubject: CurrentValueSubject<[Space], Never>
    private let yabaiRunningSubject: CurrentValueSubject<Bool, Never>

    var lastFocusSpaceId: Int?
    var lastFocusWindowId: Int?

    init(spaces: [Space], isYabaiRunning: Bool) {
        spacesSubject = CurrentValueSubject(spaces)
        yabaiRunningSubject = CurrentValueSubject(isYabaiRunning)
    }

    var spacesWithWindowsPublisher: AnyPublisher<[Space], Never> {
        spacesSubject.eraseToAnyPublisher()
    }

    var yabaiRunningPublisher: AnyPublisher<Bool, Never> {
        yabaiRunningSubject.eraseToAnyPublisher()
    }

    func setSpaces(_ spaces: [Space]) {
        spacesSubject.send(spaces)
    }

    func setYabaiRunning(_ running: Bool) {
        yabaiRunningSubject.send(running)
    }

    func focusSpace(spaceId: String) throws {
        lastFocusSpaceId = Int(spaceId)
    }

    func focusWindow(windowId: String) throws {
        lastFocusWindowId = Int(windowId)
    }

    func startYabai() throws {
        yabaiRunningSubject.send(true)
    }
}
