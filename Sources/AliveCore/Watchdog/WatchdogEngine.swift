import Foundation

enum WatchdogEvent {
    case appTerminated(bundleID: String)
    case appLaunched(bundleID: String)
    case launchSucceeded(bundleID: String)
    case launchFailed(bundleID: String)
    case userPausedApp(bundleID: String)
    case userResumedApp(bundleID: String)
    case globalPauseToggled(enabled: Bool)
}

enum WatchdogAction {
    case launchApp(bundleID: String, delay: Double)
    case logRestart(bundleID: String, retryCount: Int, outcome: RestartLogEntry.Outcome)
}

struct AppWatchState {
    var backoff: BackoffState = BackoffState()
    var isPendingLaunch: Bool = false
}

struct WatchdogEngineState {
    var globalEnabled: Bool
    var appStates: [String: AppWatchState]
    var gracePeriodTracker: GracePeriodTracker

    init(globalEnabled: Bool = true) {
        self.globalEnabled = globalEnabled
        self.appStates = [:]
        self.gracePeriodTracker = GracePeriodTracker()
    }
}

struct WatchdogEngine {
    let store: WatchedAppStore

    func decide(
        state: WatchdogEngineState,
        event: WatchdogEvent
    ) -> (WatchdogEngineState, [WatchdogAction]) {
        var next = state
        var actions: [WatchdogAction] = []

        switch event {
        case .appTerminated(let bundleID):
            guard let watched = store.app(for: bundleID),
                  watched.enabled,
                  state.globalEnabled else { break }

            if state.gracePeriodTracker.isInGracePeriod(
                bundleID: bundleID,
                gracePeriodSeconds: watched.policy.gracePeriodSeconds
            ) { break }

            var appState = state.appStates[bundleID] ?? AppWatchState()
            let controller = BackoffController(policy: watched.policy)

            guard controller.shouldAttempt(appState.backoff) else {
                actions.append(.logRestart(bundleID: bundleID, retryCount: appState.backoff.retryCount, outcome: .cooldown))
                break
            }

            let delay = appState.backoff.nextDelay ?? 1.0
            appState.isPendingLaunch = true
            next.appStates[bundleID] = appState
            actions.append(.launchApp(bundleID: bundleID, delay: delay))

        case .launchSucceeded(let bundleID):
            var appState = state.appStates[bundleID] ?? AppWatchState()
            let watched = store.app(for: bundleID)
            let controller = BackoffController(policy: watched?.policy ?? .default)
            let oldCount = appState.backoff.retryCount
            appState.backoff = controller.recordSuccess(appState.backoff)
            appState.isPendingLaunch = false
            next.appStates[bundleID] = appState
            actions.append(.logRestart(bundleID: bundleID, retryCount: oldCount, outcome: .success))

        case .launchFailed(let bundleID):
            var appState = state.appStates[bundleID] ?? AppWatchState()
            let watched = store.app(for: bundleID)
            let controller = BackoffController(policy: watched?.policy ?? .default)
            appState.backoff = controller.recordFailure(appState.backoff)
            appState.isPendingLaunch = false
            next.appStates[bundleID] = appState

            if controller.shouldAttempt(appState.backoff), let delay = appState.backoff.nextDelay {
                actions.append(.launchApp(bundleID: bundleID, delay: delay))
            } else {
                actions.append(.logRestart(bundleID: bundleID, retryCount: appState.backoff.retryCount, outcome: .failed))
            }

        case .appLaunched(let bundleID):
            next.gracePeriodTracker.clear(bundleID: bundleID)

        case .userPausedApp(let bundleID):
            next.gracePeriodTracker.recordUserQuit(bundleID: bundleID)

        case .userResumedApp(let bundleID):
            next.gracePeriodTracker.clear(bundleID: bundleID)

        case .globalPauseToggled(let enabled):
            next.globalEnabled = enabled
        }

        return (next, actions)
    }
}
