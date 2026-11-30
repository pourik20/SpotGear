/// Market segment chosen by the system model before it names a price.
/// The segment anchors the price magnitude, which the small on-device model gets wrong on its own.
enum VehicleMarketSegment: String, CaseIterable, Sendable {
    case budget, mainstream, premium, sports, luxury, supercar, hypercar, collectible

    /// Plausible used prices in euros. Model answers outside the band are clamped into it.
    var usedPriceBandEUR: ClosedRange<Int> {
        switch self {
        case .budget: 500...25_000
        case .mainstream: 1_000...60_000
        case .premium: 3_000...150_000
        case .sports: 15_000...400_000
        case .luxury: 30_000...800_000
        case .supercar: 80_000...1_000_000
        case .hypercar: 500_000...10_000_000
        case .collectible: 50_000...20_000_000
        }
    }

    /// Converts a model answer in euros to a sanitized CZK range, or nil when the answer is unusable.
    func usedPriceCZK(lowerEUR: Int, upperEUR: Int) -> ClosedRange<Int>? {
        guard lowerEUR > 0, upperEUR > 0 else { return nil }
        let band = usedPriceBandEUR
        let lower = min(max(min(lowerEUR, upperEUR), band.lowerBound), band.upperBound)
        let upper = min(max(max(lowerEUR, upperEUR), band.lowerBound), band.upperBound)
        return lower * PriceCurrency.czkPerEUR...upper * PriceCurrency.czkPerEUR
    }
}
