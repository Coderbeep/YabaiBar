// Copyright (c) 2026 Jakub Kubiak.

@testable import Data
import Testing

struct FullscreenDisplayStateTrackerTests {
    @Test
    func `requires two matching observations before changing stable state`() {
        var tracker = FullscreenDisplayStateTracker()

        #expect(tracker.observe([7]) == nil)
        #expect(tracker.stableDisplayIDs.isEmpty)
        #expect(tracker.observe([7]) == [7])
        #expect(tracker.stableDisplayIDs == [7])
    }

    @Test
    func `failed observation preserves stable state and resets candidate`() {
        var tracker = FullscreenDisplayStateTracker(initialDisplayIDs: [7])

        #expect(tracker.observe([]) == nil)
        #expect(tracker.observe(nil) == nil)
        #expect(tracker.stableDisplayIDs == [7])
        #expect(tracker.observe([]) == nil)
        #expect(tracker.observe([])?.isEmpty == true)
    }

    @Test
    func `conflicting observation restarts confirmation`() {
        var tracker = FullscreenDisplayStateTracker()

        #expect(tracker.observe([7]) == nil)
        #expect(tracker.observe([8]) == nil)
        #expect(tracker.observe([8]) == [8])
    }

    @Test
    func `can confirm removal immediately while still debouncing addition`() {
        var tracker = FullscreenDisplayStateTracker(
            initialDisplayIDs: [7, 8],
            requiredRemovalConfirmationCount: 1
        )

        #expect(tracker.observe([8]) == [8])
        #expect(tracker.stableDisplayIDs == [8])

        #expect(tracker.observe([7, 8]) == nil)
        #expect(tracker.stableDisplayIDs == [8])
        #expect(tracker.observe([7, 8]) == [7, 8])
    }
}
