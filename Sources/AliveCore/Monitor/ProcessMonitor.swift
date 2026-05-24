import AppKit

final class ProcessMonitor {
    var onTerminate: ((String) -> Void)?
    var onLaunch: ((String) -> Void)?

    private var recentTerminations: [String: Date] = [:]
    private let debounceSecs: Double = 0.2

    func start() {
        let nc = NSWorkspace.shared.notificationCenter
        nc.addObserver(
            self,
            selector: #selector(appDidTerminate(_:)),
            name: NSWorkspace.didTerminateApplicationNotification,
            object: nil
        )
        nc.addObserver(
            self,
            selector: #selector(appDidLaunch(_:)),
            name: NSWorkspace.didLaunchApplicationNotification,
            object: nil
        )
    }

    func stop() {
        NSWorkspace.shared.notificationCenter.removeObserver(self)
    }

    @objc private func appDidTerminate(_ note: Notification) {
        guard let app = note.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication,
              let bundleID = app.bundleIdentifier else { return }
        let now = Date()
        if let last = recentTerminations[bundleID], now.timeIntervalSince(last) < debounceSecs { return }
        recentTerminations[bundleID] = now
        onTerminate?(bundleID)
    }

    @objc private func appDidLaunch(_ note: Notification) {
        guard let app = note.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication,
              let bundleID = app.bundleIdentifier else { return }
        onLaunch?(bundleID)
    }
}
