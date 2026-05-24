import AppKit

final class StatusBarController {
    private var statusItem: NSStatusItem!
    private weak var appDelegate: AppDelegate?

    init(appDelegate: AppDelegate) {
        self.appDelegate = appDelegate
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        statusItem.button?.image = MenuIconRenderer.statusBarImage(
            for: .init(globalEnabled: true, hasCooldown: false)
        )
        statusItem.button?.action = #selector(statusBarClicked)
        statusItem.button?.target = self
        statusItem.button?.sendAction(on: [.leftMouseUp, .rightMouseUp])
    }

    func updateIcon(globalEnabled: Bool, hasCooldown: Bool) {
        statusItem.button?.image = MenuIconRenderer.statusBarImage(
            for: .init(globalEnabled: globalEnabled, hasCooldown: hasCooldown)
        )
    }

    @objc private func statusBarClicked() {
        buildAndShowMenu()
    }

    private func buildAndShowMenu() {
        guard let delegate = appDelegate else { return }
        let menu = NSMenu()

        let state = delegate.engineState
        let store = delegate.store

        let stateTitle = state.globalEnabled ? "Alive — Watching" : "Alive — Paused"
        let stateItem = NSMenuItem(title: stateTitle, action: nil, keyEquivalent: "")
        stateItem.isEnabled = false
        menu.addItem(stateItem)
        menu.addItem(.separator())

        for app in store.apps {
            let appState = state.appStates[app.bundleID]
            let subtitle = buildSubtitle(for: app, appState: appState)
            let item = NSMenuItem(title: "\(app.name)  \(subtitle)", action: nil, keyEquivalent: "")
            item.image = iconSmall(for: app.bundleID)

            let sub = NSMenu()

            let pauseTitle = state.gracePeriodTracker.isInGracePeriod(
                bundleID: app.bundleID,
                gracePeriodSeconds: app.policy.gracePeriodSeconds
            ) ? "Resume Watching" : "Pause for \(Int(app.policy.gracePeriodSeconds))s"
            let pauseItem = NSMenuItem(title: pauseTitle, action: #selector(toggleGrace(_:)), keyEquivalent: "")
            pauseItem.target = self
            pauseItem.representedObject = app.bundleID
            sub.addItem(pauseItem)

            let enableItem = NSMenuItem(
                title: app.enabled ? "Disable Watching" : "Enable Watching",
                action: #selector(toggleEnabled(_:)),
                keyEquivalent: ""
            )
            enableItem.target = self
            enableItem.representedObject = app.id.uuidString
            sub.addItem(enableItem)

            sub.addItem(.separator())

            let removeItem = NSMenuItem(title: "Remove from List", action: #selector(removeApp(_:)), keyEquivalent: "")
            removeItem.target = self
            removeItem.representedObject = app.id.uuidString
            sub.addItem(removeItem)

            item.submenu = sub
            menu.addItem(item)
        }

        menu.addItem(.separator())

        let addItem = NSMenuItem(title: "Add Application…", action: #selector(addApp), keyEquivalent: "")
        addItem.target = self
        menu.addItem(addItem)

        let manageItem = NSMenuItem(title: "Manage Applications…", action: #selector(openManager), keyEquivalent: "")
        manageItem.target = self
        menu.addItem(manageItem)

        menu.addItem(.separator())

        let globalTitle = state.globalEnabled ? "Pause All Watching" : "Resume All Watching"
        let globalItem = NSMenuItem(title: globalTitle, action: #selector(toggleGlobal), keyEquivalent: "")
        globalItem.target = self
        menu.addItem(globalItem)

        let logItem = NSMenuItem(title: "View Restart Log…", action: #selector(openLog), keyEquivalent: "")
        logItem.target = self
        menu.addItem(logItem)

        let settingsItem = NSMenuItem(title: "Settings…", action: #selector(openSettings), keyEquivalent: ",")
        settingsItem.target = self
        menu.addItem(settingsItem)

        menu.addItem(.separator())

        let aboutItem = NSMenuItem(title: "About Alive", action: #selector(openAbout), keyEquivalent: "")
        aboutItem.target = self
        menu.addItem(aboutItem)

        let quitItem = NSMenuItem(title: "Quit", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        menu.addItem(quitItem)

        statusItem.menu = menu
        statusItem.button?.performClick(nil)
        statusItem.menu = nil
    }

    private func buildSubtitle(for app: WatchedApp, appState: AppWatchState?) -> String {
        guard app.enabled else { return "⏸" }
        if let state = appState {
            if state.backoff.isInCooldown { return "⚠️ \(state.backoff.retryCount) fails" }
            if state.backoff.retryCount > 0 { return "↺ \(state.backoff.retryCount)" }
        }
        return "✓"
    }

    private func iconSmall(for bundleID: String) -> NSImage? {
        let icon = BundleResolver.shared.icon(for: bundleID)
        icon.size = NSSize(width: 16, height: 16)
        return icon
    }

    @objc private func toggleGlobal() {
        appDelegate?.handleToggleGlobal()
    }

    @objc private func addApp() {
        AddAppPicker.pick { [weak self] app in
            guard let app else { return }
            self?.appDelegate?.handleAddApp(app)
        }
    }

    @objc private func removeApp(_ sender: NSMenuItem) {
        guard let idStr = sender.representedObject as? String,
              let id = UUID(uuidString: idStr) else { return }
        appDelegate?.handleRemoveApp(id: id)
    }

    @objc private func toggleEnabled(_ sender: NSMenuItem) {
        guard let idStr = sender.representedObject as? String,
              let id = UUID(uuidString: idStr) else { return }
        appDelegate?.handleToggleEnabled(id: id)
    }

    @objc private func toggleGrace(_ sender: NSMenuItem) {
        guard let bundleID = sender.representedObject as? String else { return }
        appDelegate?.handleToggleGrace(bundleID: bundleID)
    }

    @objc private func openManager() {
        appDelegate?.openManager()
    }

    @objc private func openSettings() {
        appDelegate?.openSettings()
    }

    @objc private func openLog() {
        appDelegate?.openLog()
    }

    @objc private func openAbout() {
        appDelegate?.openAbout()
    }
}
