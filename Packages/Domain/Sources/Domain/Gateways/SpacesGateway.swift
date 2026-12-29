// Copyright (c) 2025 AeroSpaceBar by Ronen Druker.

import Combine
import Foundation

/// Native Space and window state and the commands used by the bar.
@MainActor
public protocol SpacesGateway {
    // MARK: - Publishers for Reactive Data Flow

    /// Publisher that emits spaces with their associated windows updates.
    var spacesWithWindowsPublisher: AnyPublisher<[Space], Never> { get }

    /// Publisher that emits yabai running status updates.
    var yabaiRunningPublisher: AnyPublisher<Bool, Never> { get }

    // MARK: - Async Operations (trigger updates via publishers)

    /// Focuses a specific space.
    /// - Parameters:
    ///   - spaceId: The identifier of the space to focus
    /// - Throws: AppError if the operation fails
    func focusSpace(spaceId: String) async throws

    /// Focuses a specific window.
    /// - Parameter windowId: The identifier of the window to focus
    /// - Throws: AppError if the operation fails
    func focusWindow(windowId: String) async throws

    /// Starts yabai if it's not currently running.
    /// - Throws: AppError if starting yabai fails
    func startYabai() async throws
}
