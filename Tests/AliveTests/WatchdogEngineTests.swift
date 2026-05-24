// Run with: swift test (requires Xcode)
import Foundation
@testable import AliveCore

func testWatchdogEngine() {
    let bundleID = "com.test.app"
    let app = WatchedApp(bundleID: bundleID, name: "Test")
    let store = WatchedAppStore(apps: [app])
    let engine = WatchdogEngine(store: store)
    let state = WatchdogEngineState(globalEnabled: true)

    // Termination triggers launch
    let (_, actions) = engine.decide(state: state, event: .appTerminated(bundleID: bundleID))
    let hasLaunch = actions.contains { if case .launchApp(let id, _) = $0 { return id == bundleID }; return false }
    assert(hasLaunch, "termination triggers launch")

    // Ignored when globally paused
    let pausedState = WatchdogEngineState(globalEnabled: false)
    let (_, noActions) = engine.decide(state: pausedState, event: .appTerminated(bundleID: bundleID))
    assert(noActions.isEmpty, "ignored when globally paused")

    // Ignored in grace period
    let (stateAfterPause, _) = engine.decide(state: state, event: .userPausedApp(bundleID: bundleID))
    let (_, graceActions) = engine.decide(state: stateAfterPause, event: .appTerminated(bundleID: bundleID))
    assert(graceActions.isEmpty, "ignored in grace period")

    // Global toggle
    let (toggled, _) = engine.decide(state: state, event: .globalPauseToggled(enabled: false))
    assert(!toggled.globalEnabled)

    // Unknown app ignored
    let (_, unknownActions) = engine.decide(state: state, event: .appTerminated(bundleID: "com.unknown"))
    assert(unknownActions.isEmpty, "unknown app ignored")
}
