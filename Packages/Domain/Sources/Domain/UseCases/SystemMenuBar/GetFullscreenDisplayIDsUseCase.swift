// Copyright (c) 2026 Jakub Kubiak.

import Combine
import Foundation

/// Provides the confirmed native-fullscreen state independently for every display.
@MainActor
public final class GetFullscreenDisplayIDsUseCase {
    private let systemMenuBarGateway: SystemMenuBarGateway

    public init(systemMenuBarGateway: SystemMenuBarGateway) {
        self.systemMenuBarGateway = systemMenuBarGateway
    }

    public func execute() -> AnyPublisher<Set<UInt32>, Never> {
        systemMenuBarGateway.fullscreenDisplayIDsPublisher
    }
}
