import SwiftUI

extension SpotRarity {
    var title: LocalizedStringKey {
        switch self {
        case .unknown: "Undetermined Rarity"
        case .common: "Common"
        case .uncommon: "Uncommon"
        case .rare: "Rare"
        case .epic: "Epic"
        case .legendary: "Legendary"
        case .mythic: "Mythic"
        }
    }

    var color: Color {
        switch self {
        case .unknown, .common: Theme.textSecondary
        case .uncommon: Theme.lime
        case .rare: Theme.sky
        case .epic: Color(hex: 0xC4B5FD)
        case .legendary: Color(hex: 0xFB923C)
        case .mythic: Color(hex: 0xF87171)
        }
    }
}

struct RarityBadge: View {
    let rarity: SpotRarity
    let xp: Int

    var body: some View {
        (Text(rarity.title) + Text(verbatim: " · \(xp) XP"))
        .font(.pixelHeadline)
        .lineLimit(1)
        .minimumScaleFactor(0.5)
        .foregroundStyle(rarity.color)
        .accessibilityElement(children: .combine)
    }
}

/// A compact reward emblem with the same pixel-cut silhouette as the cards.
struct CardRarityBadge: View {
    let rarity: SpotRarity
    @ScaledMetric(relativeTo: .headline) private var labelHeight = 24

    var body: some View {
        Text(rarity.title)
            .font(.pixelHeadline)
            .lineLimit(1)
            .minimumScaleFactor(0.5)
        .foregroundStyle(rarity.color)
        .frame(minHeight: labelHeight)
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background {
            PixelCornerShape(step: 2)
                .fill(rarity.color.opacity(0.25))
                .offset(y: 2)
            PixelCornerShape(step: 2)
                .fill(Theme.panel)
                .overlay {
                    PixelCornerShape(step: 2)
                        .fill(LinearGradient(
                            colors: [rarity.color.opacity(0.3), rarity.color.opacity(0.08)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ))
                }
        }
        .overlay {
            PixelCornerShape(step: 2)
                .strokeBorder(rarity.color.opacity(0.65), lineWidth: 1)
        }
        .padding(.bottom, 2)
    }
}
