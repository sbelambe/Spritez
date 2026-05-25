import Foundation
import Observation

@Observable
final class SpriteFrame: Identifiable {
    var id: UUID
    var durationMs: Int   // frame display time in milliseconds
    var layers: [PixelLayer]
    let width: Int
    let height: Int

    init(id: UUID = UUID(), width: Int, height: Int, durationMs: Int = 100) {
        self.id         = id
        self.width      = width
        self.height     = height
        self.durationMs = durationMs
        let bg = PixelLayer(name: "Layer 1", width: width, height: height)
        self.layers = [bg]
    }

    var activeLayer: PixelLayer? { layers.first }

    func addLayer(name: String? = nil) -> PixelLayer {
        let count = layers.count + 1
        let layer = PixelLayer(name: name ?? "Layer \(count)", width: width, height: height)
        layers.insert(layer, at: 0)
        return layer
    }

    func removeLayer(at index: Int) {
        guard layers.count > 1, layers.indices.contains(index) else { return }
        layers.remove(at: index)
    }

    func moveLayer(from source: Int, to destination: Int) {
        guard layers.indices.contains(source), layers.indices.contains(destination) else { return }
        let layer = layers.remove(at: source)
        layers.insert(layer, at: destination)
    }

    func duplicate() -> SpriteFrame {
        let copy = SpriteFrame(id: UUID(), width: width, height: height, durationMs: durationMs)
        copy.layers = layers.map { $0.duplicate() }
        return copy
    }
}

// MARK: - Persistence DTO

struct SpriteFrameData: Codable {
    var id: UUID
    var durationMs: Int
    var layers: [PixelLayerData]
    var width: Int
    var height: Int

    init(from frame: SpriteFrame) {
        id         = frame.id
        durationMs = frame.durationMs
        layers     = frame.layers.map { PixelLayerData(from: $0) }
        width      = frame.width
        height     = frame.height
    }

    func toFrame() -> SpriteFrame {
        let frame = SpriteFrame(id: id, width: width, height: height, durationMs: durationMs)
        if !layers.isEmpty {
            frame.layers = layers.map { $0.toLayer() }
        }
        return frame
    }
}
