import Foundation

struct GracePeriodTracker {
    private var quitTimes: [String: Date] = [:]

    mutating func recordUserQuit(bundleID: String) {
        quitTimes = quitTimes.merging([bundleID: Date()]) { _, new in new }
    }

    mutating func clear(bundleID: String) {
        quitTimes.removeValue(forKey: bundleID)
    }

    func isInGracePeriod(bundleID: String, gracePeriodSeconds: Double) -> Bool {
        guard let quitTime = quitTimes[bundleID] else { return false }
        return Date().timeIntervalSince(quitTime) < gracePeriodSeconds
    }
}
