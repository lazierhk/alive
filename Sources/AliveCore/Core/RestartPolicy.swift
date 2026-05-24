import Foundation

struct RestartPolicy: Codable, Equatable {
    var gracePeriodSeconds: Double
    var maxRetries: Int
    var backoffSchedule: [Double]

    static let `default` = RestartPolicy(
        gracePeriodSeconds: 10,
        maxRetries: 5,
        backoffSchedule: [1, 2, 5, 10, 30]
    )
}
