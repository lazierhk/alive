import AppKit

final class ProcessPoller {
    var onMissingApp: ((String) -> Void)?

    private var timer: Timer?
    private var getWatchedBundleIDs: (() -> [String])?

    func start(getWatchedBundleIDs: @escaping () -> [String]) {
        self.getWatchedBundleIDs = getWatchedBundleIDs
        timer = Timer.scheduledTimer(withTimeInterval: 30, repeats: true) { [weak self] _ in
            self?.poll()
        }
    }

    func stop() {
        timer?.invalidate()
        timer = nil
    }

    private func poll() {
        guard let ids = getWatchedBundleIDs?() else { return }
        let running = Set(
            NSWorkspace.shared.runningApplications.compactMap(\.bundleIdentifier)
        )
        for bundleID in ids where !running.contains(bundleID) {
            onMissingApp?(bundleID)
        }
    }
}
