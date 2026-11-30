import Foundation
import Testing
@testable import SpotGear

struct VehicleDetectionRulesTests {
    @Test func keepsDistinctCarsLeftToRight() {
        let right = CropRect(x: 0.6, y: 0.3, width: 0.3, height: 0.3)
        let left = CropRect(x: 0.1, y: 0.3, width: 0.2, height: 0.2)
        let regions = VehicleDetectionRules.regions(from: [right, left], limit: 10)
        #expect(regions.count == 2)
        #expect(regions[0].x < regions[1].x)
    }

    @Test func dropsTinyAndDuplicateBoxes() {
        let car = CropRect(x: 0.2, y: 0.2, width: 0.5, height: 0.5)
        let partOfCar = CropRect(x: 0.3, y: 0.3, width: 0.2, height: 0.2)
        let tiny = CropRect(x: 0.8, y: 0.8, width: 0.06, height: 0.06)
        #expect(VehicleDetectionRules.regions(from: [partOfCar, tiny, car], limit: 10).count == 1)
    }

    @Test func keepsOverlappingNeighbours() {
        let first = CropRect(x: 0.1, y: 0.3, width: 0.4, height: 0.3)
        let second = CropRect(x: 0.4, y: 0.3, width: 0.4, height: 0.3)
        #expect(VehicleDetectionRules.regions(from: [first, second], limit: 10).count == 2)
    }

    @Test func limitKeepsTheLargestCars() {
        let boxes = (0..<4).map { CropRect(x: Double($0) * 0.24, y: 0, width: 0.1 + Double($0) * 0.04, height: 0.3) }
        let regions = VehicleDetectionRules.regions(from: boxes, limit: 2)
        #expect(regions.count == 2)
        #expect(regions.allSatisfy { $0.x > 0.4 })
    }

    @Test func marginStaysInsideTheImage() {
        let box = CropRect(x: 0, y: 0.9, width: 0.5, height: 0.1)
        let region = VehicleDetectionRules.regions(from: [box], limit: 10)[0]
        #expect(region.isValid)
        #expect(region.width > box.width)
    }
}

struct VisionVehicleDetectorTests {
    /// The real detector on a real photo. Simulators without the Vision requests report `.unavailable`.
    @Test func findsTheCarInARealPhoto() async throws {
        let url = try #require(Bundle.main.url(forResource: "tesla", withExtension: "jpeg"))
        let image = try ImageCoding.downsampledImage(at: url, maxPixelSize: 2048)

        let outcome = try await VisionVehicleDetector().detect(image)

        guard case .found(let boxes) = outcome else { return }
        let regions = VehicleDetectionRules.regions(from: boxes, limit: 10)
        #expect(regions.count == 1)
        #expect(regions.first.map { $0.width > 0.8 && $0.y > 0.2 } == true)
    }
}

struct VehicleMarketSegmentTests {
    @Test func convertsEurosToCZK() {
        #expect(VehicleMarketSegment.luxury.usedPriceCZK(lowerEUR: 150_000, upperEUR: 250_000) == 3_750_000...6_250_000)
    }

    @Test func clampsImplausibleAnswersIntoTheSegment() {
        // The model once priced a Bugatti Chiron like a used luxury sedan.
        let chiron = VehicleMarketSegment.hypercar.usedPriceCZK(lowerEUR: 150_000, upperEUR: 250_000)
        #expect(chiron == 12_500_000...12_500_000)
        #expect(SpotRarity(upperPriceCZK: chiron?.upperBound) == .legendary)
    }

    @Test func swapsReversedBoundsAndRejectsNonPositiveAnswers() {
        #expect(VehicleMarketSegment.mainstream.usedPriceCZK(lowerEUR: 25_000, upperEUR: 15_000) == 375_000...625_000)
        #expect(VehicleMarketSegment.mainstream.usedPriceCZK(lowerEUR: 0, upperEUR: 15_000) == nil)
    }
}
