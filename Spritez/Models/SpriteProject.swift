import Foundation
import Observation

@Observable
final class SpriteProject: Identifiable {
    var id: UUID
    var name: String
    var createdAt: Date
    var modifiedAt: Date
    var styleGuide: StyleGuide
    var palette: ColorPalette
    var sprites: [Sprite]
    var checklist: [ChecklistCategory]

    init(id: UUID = UUID(), name: String, styleGuide: StyleGuide = .default) {
        self.id         = id
        self.name       = name
        self.createdAt  = Date()
        self.modifiedAt = Date()
        self.styleGuide = styleGuide
        self.palette    = ColorPalette.pico8
        self.sprites    = []
        self.checklist  = GenreChecklists.checklist(for: styleGuide.genre)
    }

    var canvasSize: Int { styleGuide.resolution.rawValue }

    // MARK: Sprites

    @discardableResult
    func addSprite(name: String, category: String = "General") -> Sprite {
        let sprite = Sprite(name: name, category: category, width: canvasSize, height: canvasSize)
        sprites.append(sprite)
        modifiedAt = Date()
        return sprite
    }

    // Creates a sprite and links it to a checklist item.
    @discardableResult
    func openOrCreateSprite(for item: ChecklistItem) -> Sprite {
        // If already linked, return the existing sprite.
        if let sid = item.spriteId, let existing = sprites.first(where: { $0.id == sid }) {
            return existing
        }
        // Find the category so the sprite appears in the right section.
        let category = checklist.first(where: { $0.items.contains(item) })?.name ?? "General"
        let sprite = Sprite(
            name: item.name, category: category,
            width: canvasSize, height: canvasSize,
            checklistItemId: item.id
        )
        sprites.append(sprite)
        // Link back.
        linkSprite(sprite, toItem: item)
        modifiedAt = Date()
        return sprite
    }

    func linkSprite(_ sprite: Sprite, toItem item: ChecklistItem) {
        for ci in checklist.indices {
            if let ii = checklist[ci].items.firstIndex(where: { $0.id == item.id }) {
                checklist[ci].items[ii].spriteId = sprite.id
                sprite.checklistItemId = item.id
                return
            }
        }
    }

    func removeSprite(at index: Int) {
        guard sprites.indices.contains(index) else { return }
        let sprite = sprites[index]
        sprites.remove(at: index)
        // Unlink from checklist
        for ci in checklist.indices {
            for ii in checklist[ci].items.indices where checklist[ci].items[ii].spriteId == sprite.id {
                checklist[ci].items[ii].spriteId = nil
            }
        }
        modifiedAt = Date()
    }

    // MARK: Completion stats

    var completedCount: Int { sprites.filter(\.isComplete).count }

    var completionPercent: Double {
        guard !sprites.isEmpty else { return 0 }
        return Double(completedCount) / Double(sprites.count) * 100
    }

    func isComplete(_ item: ChecklistItem) -> Bool {
        guard let sid = item.spriteId else { return false }
        return sprites.first(where: { $0.id == sid })?.isComplete ?? false
    }

    // MARK: Checklist helpers

    var tier1Items: [ChecklistItem]   { checklist.flatMap(\.items).filter { $0.tier == 1 } }
    var tier2Items: [ChecklistItem]   { checklist.flatMap(\.items).filter { $0.tier == 2 } }
    var tier3Items: [ChecklistItem]   { checklist.flatMap(\.items).filter { $0.tier == 3 } }

    var tier1Complete: Bool { tier1Items.allSatisfy { isComplete($0) } }
}

// MARK: - Persistence DTO

struct SpriteProjectData: Codable {
    var id: UUID
    var name: String
    var createdAt: Date
    var modifiedAt: Date
    var styleGuide: StyleGuide
    var palette: ColorPalette
    var sprites: [SpriteData]
    var checklist: [ChecklistCategory]

    init(from project: SpriteProject) {
        id         = project.id
        name       = project.name
        createdAt  = project.createdAt
        modifiedAt = project.modifiedAt
        styleGuide = project.styleGuide
        palette    = project.palette
        sprites    = project.sprites.map { SpriteData(from: $0) }
        checklist  = project.checklist
    }

    func toProject() -> SpriteProject {
        let project = SpriteProject(id: id, name: name, styleGuide: styleGuide)
        project.createdAt  = createdAt
        project.modifiedAt = modifiedAt
        project.palette    = palette
        project.sprites    = sprites.map { $0.toSprite() }
        project.checklist  = checklist
        return project
    }
}
