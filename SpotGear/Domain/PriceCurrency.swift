import Foundation

enum PriceCurrency: String, CaseIterable {
    case eur = "EUR"
    case usd = "USD"
    case czk = "CZK"

    static let preferenceKey = "priceCurrency"
    static let czkPerEUR = 25

    // Display-only approximations. Reward thresholds and saved amounts use CZK.
    private var czkPerUnit: Double {
        switch self {
        case .eur: Double(Self.czkPerEUR)
        case .usd: 22
        case .czk: 1
        }
    }

    func format(_ amountCZK: Int, locale: Locale) -> String {
        (Double(amountCZK) / czkPerUnit)
            .formatted(.currency(code: rawValue).presentation(.isoCode).precision(.fractionLength(0)).locale(locale))
    }

    func format(_ rangeCZK: ClosedRange<Int>, locale: Locale) -> String {
        "\(format(rangeCZK.lowerBound, locale: locale)) – \(format(rangeCZK.upperBound, locale: locale))"
    }
}
