import UIKit

enum ExportError: LocalizedError {
    case renderFailed
    case encodingFailed

    var errorDescription: String? {
        switch self {
        case .renderFailed:   return "Failed to render sprite to image."
        case .encodingFailed: return "Failed to encode PNG data."
        }
    }
}

// JSON metadata written alongside every sprite-sheet export.
struct SpriteSheetMetadata: Codable {
    var name: String
    var frameWidth: Int
    var frameHeight: Int
    var frameCount: Int
    var sheetWidth: Int
    var sheetHeight: Int
    var frames: [FrameMetadata]

    struct FrameMetadata: Codable {
        var index: Int
        var x: Int
        var y: Int
        var durationMs: Int
    }
}

enum PNGExporter {

    // Single frame (all visible layers composited) at integer scale.
    static func exportFrame(_ frame: SpriteFrame, width: Int, height: Int, scale: Int = 1) throws -> Data {
        let pixels = LayerCompositor.composite(frame: frame, width: width, height: height)
        guard let image = pixelsToImage(pixels, width: width, height: height, scale: scale) else {
            throw ExportError.renderFailed
        }
        guard let data = image.pngData() else { throw ExportError.encodingFailed }
        return data
    }

    // Horizontal sprite sheet — one row of frames side by side.
    static func exportSheet(_ sprite: Sprite, scale: Int = 1) throws -> Data {
        let fw = sprite.width, fh = sprite.height
        let totalW = fw * sprite.frames.count
        let composites = sprite.frames.map { LayerCompositor.composite(frame: $0, width: fw, height: fh) }

        UIGraphicsBeginImageContextWithOptions(
            CGSize(width: totalW * scale, height: fh * scale), false, 1)
        defer { UIGraphicsEndImageContext() }

        let ctx = UIGraphicsGetCurrentContext()
        ctx?.interpolationQuality = .none

        for (i, pixels) in composites.enumerated() {
            if let img = pixelsToImage(pixels, width: fw, height: fh, scale: scale) {
                img.draw(in: CGRect(x: i * fw * scale, y: 0,
                                    width: fw * scale, height: fh * scale))
            }
        }

        guard let compositeImage = UIGraphicsGetImageFromCurrentImageContext(),
              let data = compositeImage.pngData() else {
            throw ExportError.encodingFailed
        }
        return data
    }

    // Builds JSON metadata for a sprite sheet.
    static func sheetMetadata(sprite: Sprite) -> SpriteSheetMetadata {
        let fw = sprite.width, fh = sprite.height
        let frames = sprite.frames.enumerated().map { i, frame in
            SpriteSheetMetadata.FrameMetadata(
                index: i, x: i * fw, y: 0, durationMs: frame.durationMs)
        }
        return SpriteSheetMetadata(
            name: sprite.name,
            frameWidth: fw,
            frameHeight: fh,
            frameCount: sprite.frames.count,
            sheetWidth: fw * sprite.frames.count,
            sheetHeight: fh,
            frames: frames
        )
    }

    // Saves PNG data to a temp file and returns the URL (for share sheet).
    static func saveToTemp(_ data: Data, name: String) throws -> URL {
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent(sanitize(name))
            .appendingPathExtension("png")
        try data.write(to: url)
        return url
    }

    // Saves arbitrary data with a given file extension.
    static func saveToTempData(_ data: Data, name: String, ext: String) throws -> URL {
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent(sanitize(name))
            .appendingPathExtension(ext)
        try data.write(to: url)
        return url
    }

    // MARK: - Private helpers

    private static func sanitize(_ name: String) -> String {
        name.components(separatedBy: .init(charactersIn: "/\\:*?\"<>|"))
            .joined(separator: "_")
    }

    private static func pixelsToImage(_ pixels: [UInt8], width: Int, height: Int, scale: Int) -> UIImage? {
        let colorSpace = CGColorSpaceCreateDeviceRGB()
        var mutablePixels = pixels

        guard let context = CGContext(
            data: &mutablePixels,
            width: width, height: height,
            bitsPerComponent: 8,
            bytesPerRow: width * 4,
            space: colorSpace,
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ), let cgImage = context.makeImage() else { return nil }

        if scale == 1 { return UIImage(cgImage: cgImage) }

        UIGraphicsBeginImageContextWithOptions(
            CGSize(width: width * scale, height: height * scale), false, 1)
        defer { UIGraphicsEndImageContext() }

        let ctx = UIGraphicsGetCurrentContext()
        ctx?.interpolationQuality = .none
        UIImage(cgImage: cgImage)
            .draw(in: CGRect(x: 0, y: 0, width: width * scale, height: height * scale))
        return UIGraphicsGetImageFromCurrentImageContext()
    }
}
