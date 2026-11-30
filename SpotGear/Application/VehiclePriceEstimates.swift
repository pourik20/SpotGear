import Foundation

struct NoPriceEstimator: VehiclePriceEstimator {
    func estimate(_ identity: VehicleIdentity) async -> ClosedRange<Int>? { nil }
}

#if DEBUG
struct FakeVehiclePriceEstimator: VehiclePriceEstimator {
    func estimate(_ identity: VehicleIdentity) async -> ClosedRange<Int>? { 100_000...750_000 }
}
#endif

/// Shares successful estimates between review, save and detail for this app session.
actor VehiclePriceEstimates {
    private let estimator: any VehiclePriceEstimator
    private var estimates: [VehicleIdentity: ClosedRange<Int>] = [:]
    private var pending: [VehicleIdentity: Task<ClosedRange<Int>?, Never>] = [:]

    init(estimator: any VehiclePriceEstimator) {
        self.estimator = estimator
    }

    /// Asks the model again, bypassing the cache. Only on explicit request from the user.
    func refresh(_ identity: VehicleIdentity) async -> ClosedRange<Int>? {
        guard !Task.isCancelled, identity.model != nil else { return nil }
        let estimate = await estimator.estimate(identity)
        if let estimate { estimates[identity] = estimate }
        return estimate
    }

    func estimate(_ identity: VehicleIdentity?) async -> ClosedRange<Int>? {
        guard !Task.isCancelled, let identity, identity.model != nil else { return nil }
        if let estimate = estimates[identity] { return estimate }
        if let task = pending[identity] { return await task.value }

        // The same work can be awaited by another screen or by save after a view disappears.
        let task = Task { [estimator] in await estimator.estimate(identity) }
        pending[identity] = task
        let estimate = await task.value
        estimates[identity] = estimate
        pending[identity] = nil
        return estimate
    }
}
