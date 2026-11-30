import SwiftUI

struct SpotCardView: View {
    let spot: Spot

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            SpotCardImage(
                request: spot.primaryPhoto?.imageRequest,
                style: spot.primaryPhoto?.effectiveCardStyle ?? .photo
            )
            .overlay(alignment: .topLeading) {
                BrandLogoView(make: spot.identity?.make)
                    .padding(Spacing.small)
            }
            VStack(alignment: .leading, spacing: 6) {
                HStack(alignment: .firstTextBaseline, spacing: Spacing.small) {
                    Text(verbatim: spot.displayTitle)
                        .font(.pixelHeadline)
                        .lineLimit(2, reservesSpace: true)
                        .foregroundStyle(spot.identity == nil ? Theme.textSecondary : Theme.text)
                    Spacer(minLength: 0)
                    if spot.isFavorite {
                        PixelSprite(art: .heart)
                    }
                }
                Text(verbatim: spot.identity?.detail ?? "")
                    .font(.subheadline)
                    .foregroundStyle(Theme.textSecondary)
                    .lineLimit(1, reservesSpace: true)
                CardRarityBadge(rarity: spot.rewardRarity)
            }
            .padding(Spacing.medium)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .pixelPanel(border: spot.rewardRarity.color, padding: 0)
        .contentShape(Rectangle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilitySummary)
        .accessibilityIdentifier("spot.card")
    }

    private var rarityAccessibilityTitle: String {
        switch spot.rewardRarity {
        case .unknown: String(localized: "Undetermined Rarity")
        case .common: String(localized: "Common")
        case .uncommon: String(localized: "Uncommon")
        case .rare: String(localized: "Rare")
        case .epic: String(localized: "Epic")
        case .legendary: String(localized: "Legendary")
        case .mythic: String(localized: "Mythic")
        }
    }

    private var accessibilitySummary: String {
        var parts = [spot.displayTitle]
        if let detail = spot.identity?.detail { parts.append(detail) }
        if spot.isFavorite { parts.append(String(localized: "favorite")) }
        parts.append(rarityAccessibilityTitle)
        return parts.joined(separator: ", ")
    }
}
