import CoreGraphics
import Testing
@testable import SpotGear

struct PixelArtTests {
    private func solidImage(width: Int, height: Int, inset: Int = 0) throws -> CGImage {
        let colorSpace = try #require(CGColorSpace(name: CGColorSpace.sRGB))
        let context = try #require(CGContext(
            data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0,
            space: colorSpace,
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ))
        context.setFillColor(CGColor(red: 0.8, green: 0.1, blue: 0.1, alpha: 1))
        context.fill(CGRect(x: inset, y: inset, width: width - 2 * inset, height: height - 2 * inset))
        return try #require(context.makeImage())
    }

    @Test func spriteTrimsMarginsAndAddsOutline() throws {
        let cutout = try solidImage(width: 400, height: 200, inset: 50)
        let sprite = try #require(PixelArt.carSprite(from: cutout))
        #expect(sprite.color(x: 0, y: sprite.height / 2) == PixelBitmap.outlineColor)
        #expect(sprite.alpha(x: 1, y: sprite.height / 2) == 255)
        #expect(sprite.alpha(x: 0, y: 0) == 0)
    }

    @Test func fullyTransparentCutoutGivesNoSprite() throws {
        let colorSpace = try #require(CGColorSpace(name: CGColorSpace.sRGB))
        let context = try #require(CGContext(
            data: nil, width: 40, height: 40, bitsPerComponent: 8, bytesPerRow: 0,
            space: colorSpace,
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ))
        let empty = try #require(context.makeImage())
        #expect(PixelArt.carSprite(from: empty) == nil)
    }

    @Test func quantizeLimitsPalette() {
        var bitmap = PixelBitmap(width: 64, height: 64)
        for y in 0..<64 {
            for x in 0..<64 {
                bitmap.set(RGB(red: UInt8(x * 4), green: UInt8(y * 4), blue: UInt8((x + y) * 2)), x: x, y: y)
            }
        }
        bitmap.quantize(colors: 8)
        var colors = Set<RGB>()
        for y in 0..<64 {
            for x in 0..<64 { colors.insert(bitmap.color(x: x, y: y)) }
        }
        #expect(colors.count <= 8)
    }
}
