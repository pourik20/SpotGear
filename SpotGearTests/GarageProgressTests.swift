import Testing
@testable import SpotGear

struct GarageProgressTests {
    @Test func levelsConsumeXPAndKeepRemainder() {
        // 100 XP to level 2, another 150 to level 3; repeated Rare spots give full XP.
        let spots = Array(repeating: SpotFacts(xp: SpotRarity.rare.xp), count: 3)
            + [SpotFacts()]
        let progress = GarageProgress(spots: spots)
        #expect(progress.xp == 325)
        #expect(progress.level == 3)
        #expect(progress.xpIntoLevel == 75)
        #expect(progress.xpForLevel == 200)
    }

    @Test func makesAreCountedIgnoringCaseAndDiacritics() {
        let progress = GarageProgress(spots: [SpotFacts(make: "Škoda"), SpotFacts(make: "skoda"), SpotFacts(make: "Tatra"), SpotFacts()])
        #expect(progress.makeCount == 2)
    }

    @Test func questProgressIsCappedAtGoal() {
        let progress = GarageProgress(spots: Array(repeating: SpotFacts(), count: 4))
        #expect(progress.progress(of: .firstSpot) == 1)
        #expect(progress.isCompleted(.firstSpot))
        #expect(progress.progress(of: .collector) == 4)
        #expect(!progress.isCompleted(.collector))
    }
}
