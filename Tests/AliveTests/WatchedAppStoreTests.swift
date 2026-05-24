// Run with: swift test (requires Xcode)
import Foundation
@testable import AliveCore

// These tests verify WatchedAppStore immutability invariants.
// Compile-check: types and method signatures are verified at build time.
// Runtime: requires Xcode for swift test.

func testWatchedAppStore() {
    let store = WatchedAppStore()
    let app = WatchedApp(bundleID: "com.test.app", name: "Test")

    let updated = store.adding(app)
    assert(store.apps.isEmpty, "original store unchanged after adding")
    assert(updated.apps.count == 1, "new store has one app")

    let duplicate = updated.adding(WatchedApp(bundleID: "com.test.app", name: "Test2"))
    assert(duplicate.apps.count == 1, "duplicate bundleID ignored")

    let removed = updated.removing(id: app.id)
    assert(removed.apps.isEmpty, "app removed by id")

    let a2 = WatchedApp(bundleID: "com.b", name: "B")
    let twoApps = WatchedAppStore(apps: [app, a2])
    let toggled = twoApps.updating(app.withEnabled(false))
    assert(toggled.app(for: "com.test.app")?.enabled == false, "enabled toggled")
    assert(toggled.app(for: "com.b")?.enabled == true, "other app unchanged")

    assert(updated.app(for: "com.test.app") != nil, "lookup found")
    assert(updated.app(for: "com.nonexistent") == nil, "lookup miss")
}
