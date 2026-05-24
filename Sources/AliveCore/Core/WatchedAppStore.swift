import Foundation

struct WatchedAppStore {
    private(set) var apps: [WatchedApp]

    init(apps: [WatchedApp] = []) {
        self.apps = apps
    }

    func adding(_ app: WatchedApp) -> WatchedAppStore {
        guard !apps.contains(where: { $0.bundleID == app.bundleID }) else { return self }
        return WatchedAppStore(apps: apps + [app])
    }

    func removing(id: UUID) -> WatchedAppStore {
        WatchedAppStore(apps: apps.filter { $0.id != id })
    }

    func updating(_ app: WatchedApp) -> WatchedAppStore {
        WatchedAppStore(apps: apps.map { $0.id == app.id ? app : $0 })
    }

    func app(for bundleID: String) -> WatchedApp? {
        apps.first { $0.bundleID == bundleID }
    }
}

extension WatchedAppStore {
    private static var storeURL: URL {
        let support = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        let dir = support.appendingPathComponent("Alive", isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir.appendingPathComponent("config.json")
    }

    static func load() -> WatchedAppStore {
        guard let data = try? Data(contentsOf: storeURL),
              let apps = try? JSONDecoder().decode([WatchedApp].self, from: data)
        else { return WatchedAppStore() }
        return WatchedAppStore(apps: apps)
    }

    func save() {
        guard let data = try? JSONEncoder().encode(apps) else { return }
        try? AtomicFileWriter.write(data, to: WatchedAppStore.storeURL)
    }
}
