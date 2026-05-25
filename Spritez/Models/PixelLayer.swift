import Foundation
import Observation

@Observable
final class PixelLayer: Identifiable {
    var id: UUID
    var name: String
    var isVisible: Bool
    var isLocked: Bool
    var opacity: Float
    // RGBA flat array: index = (y * width + x) * 4
    var pixels: [UInt8]
    let width: Int
    let height: Int

    init(id: UUID = UUID(), name: String, width: Int, height: Int) {
        self.id       = id
        self.name     = name
        self.width    = width
        self.height   = height
        self.isVisible = true
        self.isLocked  = false
        self.opacity   = 1.0
        self.pixels    = [UInt8](repeating: 0, count: width * height * 4)
    }

    func pixel(x: Int, y: Int) -> PixelColor {
        guard x >= 0, x < width, y >= 0, y < height else { return .clear }
        let i = (y * width + x) * 4
        return PixelColor(r: pixels[i], g: pixels[i+1], b: pixels[i+2], a: pixels[i+3])
    }

    func setPixel(x: Int, y: Int, color: PixelColor) {
        guard x >= 0, x < width, y >= 0, y < height, !isLocked else { return }
        let i = (y * width + x) * 4
        pixels[i]   = color.r
        pixels[i+1] = color.g
        pixels[i+2] = color.b
        pixels[i+3] = color.a
    }

    func clear() {
        pixels = [UInt8](repeating: 0, count: width * height * 4)
    }

    func duplicate(newName: String? = nil) -> PixelLayer {
        let copy = PixelLayer(id: UUID(), name: newName ?? "\(name) copy", width: width, height: height)
        copy.isVisible = isVisible
        copy.isLocked  = isLocked
        copy.opacity   = opacity
        copy.pixels    = pixels
        return copy
    }
}

// MARK: - Persistence DTO

struct PixelLayerData: Codable {
    var id: UUID
    var name: String
    var isVisible: Bool
    var isLocked: Bool
    var opacity: Float
    var pixelsBase64: String   // base64-encoded raw RGBA bytes
    var width: Int
    var height: Int

    init(from layer: PixelLayer) {
        id           = layer.id
        name         = layer.name
        isVisible    = layer.isVisible
        isLocked     = layer.isLocked
        opacity      = layer.opacity
        pixelsBase64 = Data(layer.pixels).base64EncodedString()
        width        = layer.width
        height       = layer.height
    }

    func toLayer() -> PixelLayer {
        let layer = PixelLayer(id: id, name: name, width: width, height: height)
        layer.isVisible = isVisible
        layer.isLocked  = isLocked
        layer.opacity   = opacity
        if let data = Data(base64Encoded: pixelsBase64) {
            layer.pixels = Array(data)
        }
        return layer
    }
}
