import AppKit

public final class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusBar: StatusBarController!
    private var monitor: ProcessMonitor!
    private var poller: ProcessPoller!
    private(set) var model: AppModel!

    private var managerWindow: ManagerWindow?
    private var settingsWindow: SettingsWindow?
    private var logWindow: LogViewerWindow?
    private var aboutWindow: AboutWindow?

    var store: WatchedAppStore { model.store }
    var engineState: WatchdogEngineState { model.engineState }

    public func applicationDidFinishLaunching(_ notification: Notification) {
        let savedStore = WatchedAppStore.load()
        let initialState = WatchdogEngineState(
            globalEnabled: AppSettings.shared.globalEnabled
        )
        model = AppModel(store: savedStore, engineState: initialState)
        statusBar = StatusBarController(appDelegate: self)

        monitor = ProcessMonitor()
        monitor.onTerminate = { [weak self] bundleID in
            self?.model.dispatch(.appTerminated(bundleID: bundleID))
            self?.updateIcon()
        }
        monitor.onLaunch = { [weak self] bundleID in
            self?.model.dispatch(.appLaunched(bundleID: bundleID))
            self?.updateIcon()
        }
        monitor.start()

        poller = ProcessPoller()
        poller.onMissingApp = { [weak self] bundleID in
            guard let self,
                  self.store.app(for: bundleID)?.enabled == true,
                  self.engineState.appStates[bundleID]?.isPendingLaunch != true
            else { return }
            self.model.dispatch(.appTerminated(bundleID: bundleID))
        }
        poller.start { [weak self] in
            self?.store.apps
                .filter { $0.enabled }
                .map { $0.bundleID } ?? []
        }
    }

    public func applicationWillTerminate(_ notification: Notification) {
        monitor.stop()
        poller.stop()
    }

    // MARK: - Actions from StatusBarController

    func handleToggleGlobal() {
        let newEnabled = !engineState.globalEnabled
        AppSettings.shared.globalEnabled = newEnabled
        model.dispatch(.globalPauseToggled(enabled: newEnabled))
        updateIcon()
    }

    func handleAddApp(_ app: WatchedApp) {
        model.addApp(app)
        updateIcon()
    }

    func handleRemoveApp(id: UUID) {
        model.removeApp(id: id)
        updateIcon()
    }

    func handleToggleEnabled(id: UUID) {
        model.toggleEnabled(id: id)
        updateIcon()
    }

    func handleToggleGrace(bundleID: String) {
        let inGrace = engineState.gracePeriodTracker.isInGracePeriod(
            bundleID: bundleID,
            gracePeriodSeconds: store.app(for: bundleID)?.policy.gracePeriodSeconds ?? 10
        )
        if inGrace {
            model.dispatch(.userResumedApp(bundleID: bundleID))
        } else {
            model.dispatch(.userPausedApp(bundleID: bundleID))
        }
    }

    // MARK: - Window management

    func openManager() {
        if managerWindow == nil {
            managerWindow = ManagerWindow(model: model)
        }
        managerWindow?.show()
    }

    func openSettings() {
        if settingsWindow == nil {
            settingsWindow = SettingsWindow()
        }
        settingsWindow?.show()
    }

    func openLog() {
        if logWindow == nil {
            logWindow = LogViewerWindow()
        }
        logWindow?.show()
    }

    func openAbout() {
        if aboutWindow == nil {
            aboutWindow = AboutWindow()
        }
        aboutWindow?.show()
    }

    private func updateIcon() {
        let hasCooldown = engineState.appStates.values.contains { $0.backoff.isInCooldown }
        statusBar.updateIcon(globalEnabled: engineState.globalEnabled, hasCooldown: hasCooldown)
    }
}
