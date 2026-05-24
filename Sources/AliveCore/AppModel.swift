import Foundation
import Combine

final class AppModel: ObservableObject {
    @Published private(set) var store: WatchedAppStore
    @Published private(set) var engineState: WatchdogEngineState

    private let engine: WatchdogEngine
    private let launcher: AppLauncher
    private let logger: RestartLogger

    init(
        store: WatchedAppStore,
        engineState: WatchdogEngineState,
        launcher: AppLauncher = AppLauncher(),
        logger: RestartLogger = .shared
    ) {
        self.store = store
        self.engineState = engineState
        self.engine = WatchdogEngine(store: store)
        self.launcher = launcher
        self.logger = logger
    }

    func dispatch(_ event: WatchdogEvent) {
        let (newState, actions) = engine.decide(state: engineState, event: event)
        engineState = newState
        execute(actions)
    }

    func addApp(_ app: WatchedApp) {
        store = store.adding(app)
        store.save()
    }

    func removeApp(id: UUID) {
        store = store.removing(id: id)
        store.save()
    }

    func toggleEnabled(id: UUID) {
        guard let app = store.apps.first(where: { $0.id == id }) else { return }
        store = store.updating(app.withEnabled(!app.enabled))
        store.save()
    }

    func pickAndAdd() {
        AddAppPicker.pick { [weak self] app in
            guard let app else { return }
            self?.addApp(app)
        }
    }

    private func execute(_ actions: [WatchdogAction]) {
        for action in actions {
            switch action {
            case .launchApp(let bundleID, let delay):
                DispatchQueue.main.asyncAfter(deadline: .now() + delay) { [weak self] in
                    self?.launcher.launch(bundleID: bundleID) { result in
                        switch result {
                        case .success:
                            self?.dispatch(.launchSucceeded(bundleID: bundleID))
                        case .failure:
                            self?.dispatch(.launchFailed(bundleID: bundleID))
                        }
                    }
                }
            case .logRestart(let bundleID, let retryCount, let outcome):
                let name = store.app(for: bundleID)?.name ?? bundleID
                let entry = RestartLogEntry(
                    timestamp: Date(),
                    bundleID: bundleID,
                    appName: name,
                    retryCount: retryCount,
                    outcome: outcome
                )
                logger.append(entry)
                log.info("Restart: \(bundleID) attempt=\(retryCount) outcome=\(outcome.rawValue)")
            }
        }
    }
}
