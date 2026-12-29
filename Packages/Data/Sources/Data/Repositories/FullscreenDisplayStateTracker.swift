// Copyright (c) 2026 Jakub Kubiak.

import Foundation

/// Keeps the last confirmed fullscreen display set while WindowServer changes Spaces.
///
/// A new observation must be returned the configured number of times before it
/// replaces the stable value. Removing fullscreen displays can use a lower count
/// than adding them so the UI returns promptly without accepting transient entry.
/// Failed observations never turn into an empty fullscreen set.
internal struct FullscreenDisplayStateTracker {
    internal private(set) var stableDisplayIDs: Set<UInt32>

    private let requiredConfirmationCount: Int
    private let requiredRemovalConfirmationCount: Int
    private var candidateDisplayIDs: Set<UInt32>?
    private var candidateConfirmationCount = 0

    internal init(
        initialDisplayIDs: Set<UInt32> = [],
        requiredConfirmationCount: Int = 2,
        requiredRemovalConfirmationCount: Int? = nil
    ) {
        stableDisplayIDs = initialDisplayIDs
        self.requiredConfirmationCount = max(1, requiredConfirmationCount)
        self.requiredRemovalConfirmationCount = max(
            1,
            requiredRemovalConfirmationCount ?? requiredConfirmationCount
        )
    }

    /// Records one detector result and returns a value only when the stable state changes.
    internal mutating func observe(_ displayIDs: Set<UInt32>?) -> Set<UInt32>? {
        guard let displayIDs else {
            resetCandidate()
            return nil
        }

        guard displayIDs != stableDisplayIDs else {
            resetCandidate()
            return nil
        }

        if candidateDisplayIDs == displayIDs {
            candidateConfirmationCount += 1
        } else {
            candidateDisplayIDs = displayIDs
            candidateConfirmationCount = 1
        }

        let confirmationCount = displayIDs.isSubset(of: stableDisplayIDs)
            ? requiredRemovalConfirmationCount
            : requiredConfirmationCount
        guard candidateConfirmationCount >= confirmationCount else {
            return nil
        }

        stableDisplayIDs = displayIDs
        resetCandidate()
        return stableDisplayIDs
    }

    private mutating func resetCandidate() {
        candidateDisplayIDs = nil
        candidateConfirmationCount = 0
    }
}
