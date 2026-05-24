import Foundation

struct BackoffState: Equatable {
    var retryCount: Int = 0
    var coolingDownUntil: Date? = nil

    var isInCooldown: Bool {
        guard let until = coolingDownUntil else { return false }
        return Date() < until
    }

    var nextDelay: Double? = nil
}

struct BackoffController {
    let policy: RestartPolicy
    private let cooldownDuration: Double = 24 * 60 * 60

    func recordSuccess(_ state: BackoffState) -> BackoffState {
        BackoffState(retryCount: 0, coolingDownUntil: nil, nextDelay: nil)
    }

    func recordFailure(_ state: BackoffState) -> BackoffState {
        let newCount = state.retryCount + 1
        if newCount > policy.maxRetries {
            return BackoffState(
                retryCount: newCount,
                coolingDownUntil: Date().addingTimeInterval(cooldownDuration),
                nextDelay: nil
            )
        }
        let idx = min(newCount - 1, policy.backoffSchedule.count - 1)
        let delay = policy.backoffSchedule[idx]
        return BackoffState(retryCount: newCount, coolingDownUntil: nil, nextDelay: delay)
    }

    func shouldAttempt(_ state: BackoffState) -> Bool {
        !state.isInCooldown
    }
}
