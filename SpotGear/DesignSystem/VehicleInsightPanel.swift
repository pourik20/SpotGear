import SwiftUI

struct VehicleInsightPanel: View {
    let identity: VehicleIdentity
    let prices: VehiclePriceEstimates

    @AppStorage(PriceCurrency.preferenceKey) private var currency: PriceCurrency = .eur
    @Environment(\.locale) private var locale
    @State private var price: ClosedRange<Int>?
    @State private var finishedIdentity: VehicleIdentity?

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.medium) {
            PixelSectionTitle("About This Car")
            if identity.model == nil {
                Text("Add a model to estimate the used price.")
                    .foregroundStyle(Theme.textSecondary)
            } else if finishedIdentity != identity {
                HStack(spacing: Spacing.small) {
                    PixelLoadingIndicator()
                    Text("Estimating used price…")
                }
                .foregroundStyle(Theme.textSecondary)
            } else if let price {
                Text("Estimated Used Price")
                    .font(.caption)
                    .foregroundStyle(Theme.textSecondary)
                Text(verbatim: currency.format(price, locale: locale))
                    .font(.pixelHeadline)
                    .foregroundStyle(Theme.gold)
                    .accessibilityIdentifier("insight.price")
                let rarity = SpotRarity(upperPriceCZK: price.upperBound)
                RarityBadge(rarity: rarity, xp: rarity.xp)
                Text("Rarity and XP are based on the upper end of this price range.")
                    .font(.footnote)
                    .foregroundStyle(Theme.textSecondary)
                Text("A rough estimate from Apple Intelligence on your device. It may be inaccurate.")
                    .font(.footnote)
                    .foregroundStyle(Theme.textSecondary)
            } else {
                Text("A used price estimate is unavailable.")
                    .foregroundStyle(Theme.textSecondary)
            }
        }
        .foregroundStyle(Theme.text)
        .frame(maxWidth: .infinity, alignment: .leading)
        .pixelPanel()
        // Without a container the panel identifier would replace the identifiers of its texts.
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("insight.panel")
        .task(id: identity) {
            finishedIdentity = nil
            guard identity.model != nil else { return }
            do {
                try await Task.sleep(for: .milliseconds(600))
                let estimate = await prices.estimate(identity)
                try Task.checkCancellation()
                price = estimate
                finishedIdentity = identity
            } catch {
                // The form changed or the panel disappeared.
            }
        }
    }
}
