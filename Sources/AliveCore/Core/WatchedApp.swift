import Foundation

struct WatchedApp: Codable, Identifiable, Equatable {
    let id: UUID
    var bundleID: String
    var name: String
    var enabled: Bool
    var policy: RestartPolicy

    init(
        id: UUID = UUID(),
        bundleID: String,
        name: String,
        enabled: Bool = true,
        policy: RestartPolicy = .default
    ) {
        self.id = id
        self.bundleID = bundleID
        self.name = name
        self.enabled = enabled
        self.policy = policy
    }

    func withEnabled(_ value: Bool) -> WatchedApp {
        WatchedApp(id: id, bundleID: bundleID, name: name, enabled: value, policy: policy)
    }

    func withPolicy(_ value: RestartPolicy) -> WatchedApp {
        WatchedApp(id: id, bundleID: bundleID, name: name, enabled: enabled, policy: value)
    }
}
