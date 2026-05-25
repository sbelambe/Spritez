import Foundation
import Observation

@Observable
final class Sprite: Identifiable {
    var id: UUID
    var name: String
    var category: String
    var frames: [SpriteFrame]
    var isComplete: Bool
    let width: Int
    let height: Int
    /// Set when this sprite was created from a checklist item.
    var checklistItemId: UUID?

    init(id: UUID = UUID(), name: String, category: String = "General",
         width: Int, height: Int, checklistItemId: UUID? = nil) {
        self.id              = id
        self.name            = name
        self.category        = category
        self.width           = width
        self.height          = height
        self.isComplete      = false
        self.checklistItemId = checklistItemId
        self.frames          = [SpriteFrame(width: width, height: height)]
    }

    var firstFrame: SpriteFrame? { frames.first }

    @discardableResult
    func addFrame() -> SpriteFrame {
        let frame = frames.last?.duplicate() ?? SpriteFrame(width: width, height: height)
        frames.append(frame)
        return frame
    }

    func removeFrame(at index: Int) {
        guard frames.count > 1, frames.indices.contains(index) else { return }
        frames.remove(at: index)
    }

    func duplicateFrame(at index: Int) {
        guard frames.indices.contains(index) else { return }
        let copy = frames[index].duplicate()
        frames.insert(copy, at: index + 1)
    }
}

// MARK: - Persistence DTO

struct SpriteData: Codable {
    var id: UUID
    var name: String
    var category: String
    var frames: [SpriteFrameData]
    var isComplete: Bool
    var width: Int
    var height: Int
    var checklistItemId: UUID?

    init(from sprite: Sprite) {
        id              = sprite.id
        name            = sprite.name
        category        = sprite.category
        frames          = sprite.frames.map { SpriteFrameData(from: $0) }
        isComplete      = sprite.isComplete
        width           = sprite.width
        height          = sprite.height
        checklistItemId = sprite.checklistItemId
    }

    func toSprite() -> Sprite {
        let sprite = Sprite(id: id, name: name, category: category,
                            width: width, height: height, checklistItemId: checklistItemId)
        sprite.isComplete = isComplete
        if !frames.isEmpty {
            sprite.frames = frames.map { $0.toFrame() }
        }
        return sprite
    }
}
