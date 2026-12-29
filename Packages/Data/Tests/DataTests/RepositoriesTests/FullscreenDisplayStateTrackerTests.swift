// Copyright (c) 2026 Jakub Kubiak.

@testable import Data
import XCTest

final class FullscreenDisplayStateTrackerTests: XCTestCase {
    func testRequiresTwoMatchingObservationsBeforeChangingStableState() {
        var tracker = FullscreenDisplayStateTracker()

        XCTAssertNil(tracker.observe([7]))
        XCTAssertEqual(tracker.stableDisplayIDs, [])
        XCTAssertEqual(tracker.observe([7]), [7])
        XCTAssertEqual(tracker.stableDisplayIDs, [7])
    }

    func testFailedObservationPreservesStableStateAndResetsCandidate() {
        var tracker = FullscreenDisplayStateTracker(initialDisplayIDs: [7])

        XCTAssertNil(tracker.observe([]))
        XCTAssertNil(tracker.observe(nil))
        XCTAssertEqual(tracker.stableDisplayIDs, [7])
        XCTAssertNil(tracker.observe([]))
        XCTAssertEqual(tracker.observe([]), [])
    }

    func testConflictingObservationRestartsConfirmation() {
        var tracker = FullscreenDisplayStateTracker()

        XCTAssertNil(tracker.observe([7]))
        XCTAssertNil(tracker.observe([8]))
        XCTAssertEqual(tracker.observe([8]), [8])
    }

    func testCanConfirmRemovalImmediatelyWhileStillDebouncingAddition() {
        var tracker = FullscreenDisplayStateTracker(
            initialDisplayIDs: [7, 8],
            requiredRemovalConfirmationCount: 1
        )

        XCTAssertEqual(tracker.observe([8]), [8])
        XCTAssertEqual(tracker.stableDisplayIDs, [8])

        XCTAssertNil(tracker.observe([7, 8]))
        XCTAssertEqual(tracker.stableDisplayIDs, [8])
        XCTAssertEqual(tracker.observe([7, 8]), [7, 8])
    }
}
