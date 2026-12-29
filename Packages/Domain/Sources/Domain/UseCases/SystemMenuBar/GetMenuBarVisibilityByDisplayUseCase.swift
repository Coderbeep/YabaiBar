// Copyright (c) 2026 Jakub Kubiak.

import Combine
import Foundation

/// Provides reactive AeroSpaceBar visibility independently for every display.
@MainActor
public final class GetMenuBarVisibilityByDisplayUseCase {
    private let systemMenuBarGateway: SystemMenuBarGateway

    public init(systemMenuBarGateway: SystemMenuBarGateway) {
        self.systemMenuBarGateway = systemMenuBarGateway
    }

    public func execute() -> AnyPublisher<[UInt32: Bool], Never> {
        systemMenuBarGateway.menuBarVisibilityByDisplayPublisher
    }
}
