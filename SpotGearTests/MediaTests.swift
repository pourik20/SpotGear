import CoreGraphics
import Foundation
import ImageIO
import Testing
@testable import SpotGear

struct ImageCodingTests {
    @Test func exifOrientationIsAppliedAndMetadataRemoved() throws {
        let data = FixtureImageFactory.quadrantsJPEG(exifOrientation: 6)
        let normalized = try ImageCoding.normalize(data: data, maxPixelSize: 4096)
        #expect(normalized.width == 400)
        #expect(normalized.height == 300)

        let image = try #require(decode(normalized.jpegData))
        let topLeft = try pixel(of: image, x: 50, y: 50)
        let topRight = try pixel(of: image, x: 350, y: 50)
        let bottomLeft = try pixel(of: image, x: 50, y: 250)
        #expect(topLeft.r > 200 && topLeft.g < 60 && topLeft.b < 60)
        #expect(topRight.g > 200 && topRight.r < 60)
        #expect(bottomLeft.b > 200 && bottomLeft.r < 60)

        let source = try #require(CGImageSourceCreateWithData(normalized.jpegData as CFData, nil))
        let properties = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any] ?? [:]
        #expect(properties[kCGImagePropertyGPSDictionary] == nil)
        let orientation = properties[kCGImagePropertyOrientation] as? Int ?? 1
        #expect(orientation == 1)
        #expect(normalized.capturedAt != nil)
    }

    @Test func largeImagesAreDownsampled() throws {
        let normalized = try ImageCoding.normalize(data: FixtureImageFactory.threeCarsJPEG(width: 3000, height: 2000), maxPixelSize: 1000)
        #expect(max(normalized.width, normalized.height) == 1000)
    }

    @Test func corruptedDataIsReportedAsUndecodable() {
        #expect(throws: MediaError.undecodable) {
            try ImageCoding.normalize(data: FixtureImageFactory.corruptedData(), maxPixelSize: 1000)
        }
    }
}

struct FileMediaStoreTests {
    @Test func commitMovesFilesAndRollbackRestoresThem() async throws {
        let root = try makeTemporaryDirectory()
        defer { removeTemporaryDirectory(root) }
        let store = FileMediaStore(rootURL: root, availableCapacity: { _ in nil })
        let importID = UUID()
        try await store.stageFile(Data([1, 2, 3]), named: "a.jpg", importID: importID)

        let receipt = try await store.commit([StagedFile(stagingName: "a.jpg", finalRelativePath: "assets/a.jpg")], importID: importID)
        #expect(FileManager.default.fileExists(atPath: root.appendingPathComponent("assets/a.jpg").path))

        await store.rollback(receipt)
        #expect(!FileManager.default.fileExists(atPath: root.appendingPathComponent("assets/a.jpg").path))
        #expect(FileManager.default.fileExists(atPath: store.stagingURL(importID: importID, fileName: "a.jpg").path))
    }

    @Test func failedCommitMovesNothing() async throws {
        let root = try makeTemporaryDirectory()
        defer { removeTemporaryDirectory(root) }
        let store = FileMediaStore(rootURL: root, availableCapacity: { _ in nil })
        let importID = UUID()
        try await store.stageFile(Data([1]), named: "a.jpg", importID: importID)
        await #expect(throws: MediaError.missingStagedFile) {
            try await store.commit([
                StagedFile(stagingName: "a.jpg", finalRelativePath: "assets/a.jpg"),
                StagedFile(stagingName: "missing.jpg", finalRelativePath: "assets/b.jpg"),
            ], importID: importID)
        }
        #expect(!FileManager.default.fileExists(atPath: root.appendingPathComponent("assets/a.jpg").path))
    }

    @Test func unsafePathsAreRejected() async throws {
        let root = try makeTemporaryDirectory()
        defer { removeTemporaryDirectory(root) }
        let store = FileMediaStore(rootURL: root, availableCapacity: { _ in nil })
        #expect(store.url(forRelativePath: "../outside") == nil)
        await #expect(throws: MediaError.unsafePath) {
            try await store.writeFile(Data(), relativePath: "assets/../../x")
        }
    }

    @Test func sweepRemovesOnlyUnreferencedFilesAndInactiveStaging() async throws {
        let root = try makeTemporaryDirectory()
        defer { removeTemporaryDirectory(root) }
        let store = FileMediaStore(rootURL: root, availableCapacity: { _ in nil })
        for path in ["assets/keep.jpg", "assets/orphan.jpg", "derived/keep-thumb.jpg", "derived/orphan.png"] {
            try await store.writeFile(Data([0]), relativePath: path)
        }
        try await store.stageFile(Data([0]), named: "x.jpg", importID: UUID())

        await store.sweepOrphans(referencedPaths: ["assets/keep.jpg", "derived/keep-thumb.jpg"])

        let fm = FileManager.default
        #expect(fm.fileExists(atPath: root.appendingPathComponent("assets/keep.jpg").path))
        #expect(fm.fileExists(atPath: root.appendingPathComponent("derived/keep-thumb.jpg").path))
        #expect(!fm.fileExists(atPath: root.appendingPathComponent("assets/orphan.jpg").path))
        #expect(!fm.fileExists(atPath: root.appendingPathComponent("derived/orphan.png").path))
        #expect(try fileCount(in: root.appendingPathComponent("staging")) == 0)
    }

    @Test func insufficientSpaceIsReported() async throws {
        let root = try makeTemporaryDirectory()
        defer { removeTemporaryDirectory(root) }
        let store = FileMediaStore(rootURL: root, availableCapacity: { _ in 1024 })
        await #expect(throws: MediaError.insufficientSpace) {
            try await store.stageSource(FixtureImageFactory.threeCarsJPEG(), importID: UUID())
        }
    }
}

@MainActor
struct CardImageLoaderTests {
    @Test func missingThumbnailIsRegeneratedFromSource() async throws {
        let root = try makeTemporaryDirectory()
        defer { removeTemporaryDirectory(root) }
        let store = FileMediaStore(rootURL: root, availableCapacity: { _ in nil })
        let normalized = try ImageCoding.normalize(data: FixtureImageFactory.threeCarsJPEG(), maxPixelSize: 2048)
        try await store.writeFile(normalized.jpegData, relativePath: "assets/source.jpg")
        let loader = CardImageLoader(media: store)
        let request = CardImageRequest(sourcePath: "assets/source.jpg", thumbnailPath: "derived/t.jpg", cutoutPath: nil, crop: .initial)

        let image = await loader.thumbnail(for: request)

        #expect(image != nil)
        #expect(FileManager.default.fileExists(atPath: root.appendingPathComponent("derived/t.jpg").path))
    }

    @Test func missingSourceAndThumbnailIsUnavailable() async throws {
        let root = try makeTemporaryDirectory()
        defer { removeTemporaryDirectory(root) }
        let loader = CardImageLoader(media: FileMediaStore(rootURL: root, availableCapacity: { _ in nil }))
        let request = CardImageRequest(sourcePath: "assets/none.jpg", thumbnailPath: "derived/none.jpg", cutoutPath: nil, crop: .initial)
        #expect(await loader.thumbnail(for: request) == nil)
    }
}

struct CutoutEnhancerTests {
    /// Transparent canvas with an opaque, low-contrast brown block in the middle.
    private func dullCutout() throws -> CGImage {
        let colorSpace = try #require(CGColorSpace(name: CGColorSpace.sRGB))
        let context = try #require(CGContext(
            data: nil, width: 200, height: 100, bitsPerComponent: 8, bytesPerRow: 0,
            space: colorSpace, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ))
        context.setFillColor(CGColor(red: 0.45, green: 0.30, blue: 0.25, alpha: 1))
        context.fill(CGRect(x: 50, y: 20, width: 100, height: 60))
        context.setFillColor(CGColor(red: 0.55, green: 0.40, blue: 0.35, alpha: 1))
        context.fill(CGRect(x: 50, y: 20, width: 50, height: 60))
        return try #require(context.makeImage())
    }

    @Test func keepsSizeTransparencyAndHueOrder() throws {
        let input = try dullCutout()
        let output = CutoutEnhancer.enhanced(input)
        #expect(output.width == input.width)
        #expect(output.height == input.height)

        #expect(try pixel(of: output, x: 5, y: 5).a == 0)
        let before = try pixel(of: input, x: 130, y: 50)
        let after = try pixel(of: output, x: 130, y: 50)
        #expect(after.a == 255)
        // Same channel order (still a warm brown), slightly more contrast, no colour shift.
        #expect(after.r > after.g && after.g > after.b)
        #expect(Int(after.r) - Int(after.b) >= Int(before.r) - Int(before.b))
    }
}
