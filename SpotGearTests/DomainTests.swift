import Foundation
import Testing
@testable import SpotGear

struct CropRectTests {
    @Test func clampedKeepsCropInsideUnitSquare() {
        let crop = CropRect(x: 0.9, y: -0.2, width: 0.5, height: 0.01).clamped()
        #expect(crop.isValid)
        #expect(crop.x == 0.5)
        #expect(crop.y == 0)
        #expect(crop.height == CropRect.minimumSide)
    }

    @Test func pixelRectIsIntegralAndNonEmpty() throws {
        let rect = try #require(CropRect(x: 0.25, y: 0.5, width: 0.5, height: 0.25).pixelRect(imageWidth: 1001, imageHeight: 401))
        #expect(rect.minX == 250)
        #expect(rect.minY == 200)
        #expect(rect.maxX <= 1001)
        #expect(rect.maxY <= 401)
        #expect(CropRect.initial.pixelRect(imageWidth: 0, imageHeight: 10) == nil)
    }

    @Test func visionConversionFlipsTheYAxis() {
        let crop = CropRect(x: 0.1, y: 0.2, width: 0.3, height: 0.4)
        let vision = crop.visionRect
        #expect(abs(vision.minY - 0.4) < 1e-9)
        let roundTrip = CropRect(visionRect: vision)
        #expect(abs(roundTrip.y - crop.y) < 1e-9)
        #expect(abs(roundTrip.height - crop.height) < 1e-9)
    }
}

struct IdentityValidationTests {
    @Test func modelWithoutMakeIsRejected() {
        #expect(IdentityValidation.validate(IdentityInput(model: "Octavia")) == .failure(.modelWithoutMake))
    }

    @Test func valuesAreTrimmed() {
        let result = IdentityValidation.validate(IdentityInput(make: " Škoda ", model: " Octavia ", generation: " ", yearText: " 2015 "), currentYear: 2026)
        #expect(result == .success(VehicleIdentity(make: "Škoda", model: "Octavia", generation: nil, year: 2015)))
    }

    @Test(arguments: ["15", "20155", "abcd", "1700", "2099", "２０１５"])
    func invalidYearsAreRejected(_ year: String) {
        #expect(IdentityValidation.validate(IdentityInput(make: "Škoda", yearText: year), currentYear: 2026) == .failure(.invalidYear))
    }
}

struct SearchTextTests {
    @Test func searchIgnoresCaseAndDiacritics() {
        #expect(SearchText.matches(query: "skoda", fields: ["Škoda", "Octavia"]))
        #expect(SearchText.matches(query: "ŠKODA oct", fields: ["Škoda", "Octavia"]))
        #expect(!SearchText.matches(query: "golf", fields: ["Škoda", "Octavia"]))
        #expect(SearchText.matches(query: "  ", fields: [nil]))
    }
}

struct RegionDraftTests {
    @Test func cropChangeInvalidatesSuggestionsAndConfirmationButKeepsText() {
        var region = RegionDraft(number: 1)
        region.input = IdentityInput(make: "Škoda")
        region.identification = .finished(.available([]))
        region.segmentation = .available(stagedFileName: "x.png")
        region.cardStyle = .cutout
        region.status = .confirmed
        region.confirmedIdentity = VehicleIdentity(make: "Škoda")

        region.updateCrop(CropRect(x: 0.1, y: 0.1, width: 0.3, height: 0.3))

        #expect(region.revision == 1)
        #expect(region.status == .pending)
        #expect(region.confirmedIdentity == nil)
        #expect(region.identification == .notStarted)
        #expect(region.segmentation == .notStarted)
        #expect(region.cardStyle == .photo)
        #expect(region.input.make == "Škoda")
    }
}

struct VehicleSuggestionRulesTests {
    @Test func keepsOrderAndLimitsToThreeWithoutInventedScores() {
        let raw = ["Škoda", "Volkswagen", "Toyota", "Ford"].map { RawVehicleSuggestion(make: $0, model: "X") }
        let candidates = VehicleSuggestionRules.candidates(from: raw, labelPrefix: "t")
        #expect(candidates.map(\.make) == ["Škoda", "Volkswagen", "Toyota"])
        #expect(candidates.allSatisfy { $0.score == nil })
    }

    @Test func dropsEmptyMakesPlaceholdersAndDuplicates() {
        let raw = [
            RawVehicleSuggestion(make: "  ", model: "Octavia"),
            RawVehicleSuggestion(make: "Unknown", model: "Octavia"),
            RawVehicleSuggestion(make: " Škoda ", model: " Octavia ", generation: "III"),
            RawVehicleSuggestion(make: "skoda", model: "OCTAVIA", generation: "iii"),
            RawVehicleSuggestion(make: "Škoda", model: "n/a", generation: "III"),
        ]
        let candidates = VehicleSuggestionRules.candidates(from: raw, labelPrefix: "t")
        #expect(candidates.count == 2)
        #expect(candidates[0].identity == VehicleIdentity(make: "Škoda", model: "Octavia", generation: "III", year: nil))
        // A generation without a model would be rejected by the form, so it is dropped as well.
        #expect(candidates[1].identity == VehicleIdentity(make: "Škoda", model: nil, generation: nil, year: nil))
        #expect(Set(candidates.map(\.label)).count == candidates.count)
    }

    @Test func legacyCandidatePayloadStillDecodes() throws {
        let legacy = #"{"version":1,"candidates":[{"label":"a","make":"BMW","score":0.4}],"rejectedAll":false}"#
        #expect(try CandidatesSnapshot.decode(Data(legacy.utf8)).candidates.first?.score == 0.4)
    }
}

struct MediaPathTests {
    @Test(arguments: ["../x", "/etc/passwd", "assets/../x", "assets/", "staging/x", "assets/.hidden", "assets/a/b"])
    func rejectsUnsafePaths(_ path: String) {
        #expect(!MediaPaths.isSafe(path))
    }
}

struct ForegroundInstancePickerTests {
    private func stats(_ label: Int, coverage: Double, distance: Double = 0) -> ForegroundInstanceStats {
        ForegroundInstanceStats(label: label, coverage: coverage, centerDistance: distance)
    }

    @Test func dominantCentralInstanceIsChosenOverSmallBystanders() {
        let pick = ForegroundInstancePicker.pick(
            [stats(1, coverage: 0.05, distance: 0.4), stats(2, coverage: 0.45, distance: 0.05), stats(3, coverage: 0.03, distance: 0.3)],
            minimumCoverage: 0.02
        )
        #expect(pick == .instance(label: 2))
    }

    @Test func comparableInstancesAreAmbiguous() {
        let pick = ForegroundInstancePicker.pick(
            [stats(1, coverage: 0.3, distance: 0.1), stats(2, coverage: 0.28, distance: 0.12)],
            minimumCoverage: 0.02
        )
        #expect(pick == .ambiguous)
    }
}
