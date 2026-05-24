// Run with: swift test (requires Xcode)
import Foundation
@testable import AliveCore

func testBackoffController() {
    let policy = RestartPolicy(
        gracePeriodSeconds: 10,
        maxRetries: 3,
        backoffSchedule: [1, 2, 5]
    )
    let ctrl = BackoffController(policy: policy)

    let s1 = ctrl.recordFailure(BackoffState())
    assert(s1.retryCount == 1)
    assert(s1.nextDelay == 1)
    assert(s1.coolingDownUntil == nil)

    var state = BackoffState()
    for _ in 0..<(policy.maxRetries + 1) {
        state = ctrl.recordFailure(state)
    }
    assert(state.coolingDownUntil != nil, "cooldown after max retries")
    assert(!ctrl.shouldAttempt(state), "no attempt during cooldown")

    let reset = ctrl.recordSuccess(s1)
    assert(reset.retryCount == 0)
    assert(reset.coolingDownUntil == nil)
}
