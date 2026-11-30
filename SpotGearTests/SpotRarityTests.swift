import Testing
@testable import SpotGear

struct SpotRarityTests {
    @Test(arguments: [
        (nil, .unknown), (0, .unknown), (-1, .unknown),
        (1, .common), (249_999, .common),
        (250_000, .uncommon), (749_999, .uncommon),
        (750_000, .rare), (1_999_999, .rare),
        (2_000_000, .epic), (4_999_999, .epic),
        (5_000_000, .legendary), (19_999_999, .legendary),
        (20_000_000, .mythic), (Int.max, .mythic)
    ] as [(Int?, SpotRarity)])
    func priceBoundariesBelongToTheHigherTier(price: Int?, expected: SpotRarity) {
        #expect(SpotRarity(upperPriceCZK: price) == expected)
    }
}
