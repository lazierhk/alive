import Foundation

final class AppSettings {
    static let shared = AppSettings()
    private let defaults = UserDefaults.standard

    var globalEnabled: Bool {
        get { defaults.object(forKey: "globalEnabled") as? Bool ?? true }
        set { defaults.set(newValue, forKey: "globalEnabled") }
    }

    var launchAtLogin: Bool {
        get { defaults.object(forKey: "launchAtLogin") as? Bool ?? false }
        set { defaults.set(newValue, forKey: "launchAtLogin") }
    }

    var defaultGracePeriod: Double {
        get { defaults.object(forKey: "defaultGracePeriod") as? Double ?? 10 }
        set { defaults.set(newValue, forKey: "defaultGracePeriod") }
    }

    var defaultMaxRetries: Int {
        get { defaults.object(forKey: "defaultMaxRetries") as? Int ?? 5 }
        set { defaults.set(newValue, forKey: "defaultMaxRetries") }
    }
}
