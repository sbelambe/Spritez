import Foundation

struct ChecklistItem: Codable, Identifiable, Equatable {
    var id: UUID
    var name: String
    var category: String
    /// 1 = prototype minimum, 2 = full release, 3 = polish
    var tier: Int
    var recommendedFrames: Int
    var notes: String
    /// Set once the user opens / creates a sprite for this item.
    var spriteId: UUID?

    init(id: UUID = UUID(), name: String, category: String, tier: Int,
         recommendedFrames: Int = 1, notes: String = "", spriteId: UUID? = nil) {
        self.id                = id
        self.name              = name
        self.category          = category
        self.tier              = tier
        self.recommendedFrames = recommendedFrames
        self.notes             = notes
        self.spriteId          = spriteId
    }

    var tierLabel: String {
        switch tier {
        case 1: return "Prototype"
        case 2: return "Release"
        default: return "Polish"
        }
    }

    var tierColor: String {
        switch tier {
        case 1: return "green"
        case 2: return "blue"
        default: return "purple"
        }
    }
}

struct ChecklistCategory: Codable, Identifiable {
    var id: UUID
    var name: String
    var items: [ChecklistItem]

    init(id: UUID = UUID(), name: String, items: [ChecklistItem]) {
        self.id    = id
        self.name  = name
        self.items = items
    }
}
