// Run with: swift test (requires Xcode)
import Foundation
@testable import AliveCore

func testGracePeriodTracker() {
    var tracker = GracePeriodTracker()
    assert(!tracker.isInGracePeriod(bundleID: "com.app", gracePeriodSeconds: 10))

    tracker.recordUserQuit(bundleID: "com.app")
    assert(tracker.isInGracePeriod(bundleID: "com.app", gracePeriodSeconds: 10))
    assert(!tracker.isInGracePeriod(bundleID: "com.other", gracePeriodSeconds: 10))

    tracker.clear(bundleID: "com.app")
    assert(!tracker.isInGracePeriod(bundleID: "com.app", gracePeriodSeconds: 10))
}
