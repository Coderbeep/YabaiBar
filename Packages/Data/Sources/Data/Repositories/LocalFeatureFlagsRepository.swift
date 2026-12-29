// Copyright (c) 2026 Jakub Kubiak.

import Combine
import Domain

/// Keeps the local bar's core features enabled without initializing licensing.
@MainActor
public final class LocalFeatureFlagsRepository: FeatureFlagsGateway {
    private let flags = CurrentValueSubject<FeatureFlags, Never>(.defaultFlags())

    public init() { }

    public var featureFlagsPublisher: AnyPublisher<FeatureFlags, Never> {
        flags.eraseToAnyPublisher()
    }

    public func setFeatureFlags(_ newFlags: FeatureFlags) {
        guard flags.value != newFlags else { return }

        flags.send(newFlags)
    }

    public func resetToDefaults() {
        setFeatureFlags(.defaultFlags())
    }
}
