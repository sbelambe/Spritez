import Foundation
import UIKit

enum LayerCompositor {

    // MARK: - Standard composite

    static func composite(frame: SpriteFrame?, width: Int, height: Int) -> [UInt8] {
        let pixelCount = width * height
        var output = [UInt8](repeating: 0, count: pixelCount * 4)
        guard let frame else { return output }
        // Layers are stored front-to-back (index 0 = topmost). Composite bottom-up.
        for layer in frame.layers.reversed() {
            guard layer.isVisible else { continue }
            blendLayer(layer.pixels, opacity: layer.opacity, tint: nil, into: &output, count: pixelCount)
        }
        return output
    }

    // MARK: - Onion-skin composite

    /// Composites previous/next frames as tinted ghost layers UNDER the current frame.
    static func compositeWithOnionSkin(
        frame: SpriteFrame?,
        prev: SpriteFrame?,
        next: SpriteFrame?,
        width: Int,
        height: Int,
        opacity: Float
    ) -> [UInt8] {
        let pixelCount = width * height
        var output = [UInt8](repeating: 0, count: pixelCount * 4)

        // Previous frame — blue tint
        if let prev {
            let pixels = composite(frame: prev, width: width, height: height)
            blendLayer(pixels, opacity: opacity, tint: (r: 0.3, g: 0.3, b: 1.0), into: &output, count: pixelCount)
        }
        // Next frame — red tint
        if let next {
            let pixels = composite(frame: next, width: width, height: height)
            blendLayer(pixels, opacity: opacity, tint: (r: 1.0, g: 0.3, b: 0.3), into: &output, count: pixelCount)
        }
        // Current frame on top at full opacity
        if let frame {
            for layer in frame.layers.reversed() {
                guard layer.isVisible else { continue }
                blendLayer(layer.pixels, opacity: layer.opacity, tint: nil, into: &output, count: pixelCount)
            }
        }
        return output
    }

    // MARK: - Hover cursor overlay

    /// Draws a 1-pixel inverted cursor at `hoverPixel` over `pixels`.
    static func applyHoverCursor(_ hoverPixel: PixelPoint?, to pixels: inout [UInt8], width: Int, height: Int) {
        guard let hp = hoverPixel,
              hp.x >= 0, hp.x < width, hp.y >= 0, hp.y < height else { return }
        let base = (hp.y * width + hp.x) * 4
        // XOR the RGB with white for visibility against any background.
        pixels[base]     = 255 - pixels[base]
        pixels[base + 1] = 255 - pixels[base + 1]
        pixels[base + 2] = 255 - pixels[base + 2]
        pixels[base + 3] = 255
    }

    // MARK: - Thumbnail

    static func thumbnail(frame: SpriteFrame?, width: Int, height: Int) -> UIImage? {
        let pixels = composite(frame: frame, width: width, height: height)
        return pixelsToImage(pixels, width: width, height: height)
    }

    // MARK: - Private helpers

    private static func blendLayer(
        _ src: [UInt8], opacity: Float,
        tint: (r: Float, g: Float, b: Float)?,
        into dst: inout [UInt8],
        count: Int
    ) {
        for i in 0..<count {
            let base = i * 4
            let rawA = Float(src[base + 3]) / 255.0 * opacity
            guard rawA > 0 else { continue }
            let bgA = Float(dst[base + 3]) / 255.0
            let outA = rawA + bgA * (1 - rawA)
            guard outA > 0 else { continue }
            let blend = { (fg: UInt8, bg: UInt8, tintFactor: Float) -> UInt8 in
                let fgF = Float(fg) / 255.0 * tintFactor
                let composite = (fgF * rawA + Float(bg) / 255.0 * bgA * (1 - rawA)) / outA
                return UInt8(min(1, composite) * 255)
            }
            let tR = tint?.r ?? 1.0
            let tG = tint?.g ?? 1.0
            let tB = tint?.b ?? 1.0
            dst[base]     = blend(src[base],     dst[base],     tR)
            dst[base + 1] = blend(src[base + 1], dst[base + 1], tG)
            dst[base + 2] = blend(src[base + 2], dst[base + 2], tB)
            dst[base + 3] = UInt8(outA * 255)
        }
    }

    static func pixelsToImage(_ pixels: [UInt8], width: Int, height: Int) -> UIImage? {
        var mutablePixels = pixels
        let colorSpace = CGColorSpaceCreateDeviceRGB()
        guard let context = CGContext(
            data: &mutablePixels,
            width: width, height: height,
            bitsPerComponent: 8,
            bytesPerRow: width * 4,
            space: colorSpace,
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ), let cgImage = context.makeImage() else { return nil }
        return UIImage(cgImage: cgImage)
    }
}
