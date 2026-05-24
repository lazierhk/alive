import Foundation

struct RestartLogEntry: Codable {
    let timestamp: Date
    let bundleID: String
    let appName: String
    let retryCount: Int
    let outcome: Outcome

    enum Outcome: String, Codable {
        case success
        case failed
        case cooldown
    }
}
