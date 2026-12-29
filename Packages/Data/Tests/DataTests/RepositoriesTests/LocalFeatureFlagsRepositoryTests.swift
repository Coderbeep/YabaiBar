// Copyright (c) 2026 Jakub Kubiak.

import Combine
@testable import Data
import Domain
import Testing

@MainActor
struct LocalFeatureFlagsRepositoryTests {
    @Test
    func `core bar features are available without a license`() {
        let repository = LocalFeatureFlagsRepository()
        var currentFlags: FeatureFlags?
        let subscription = repository.featureFlagsPublisher.sink { currentFlags = $0 }
        defer { subscription.cancel() }

        #expect(currentFlags?.enableSpaces == true)
        #expect(currentFlags?.enableGroups == true)
    }
}
