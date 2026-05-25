import Foundation

enum GameGenre: String, Codable, CaseIterable, Identifiable {
    case platformer      = "Platformer"
    case topDownRPG      = "Top-Down RPG"
    case dungeonCrawler  = "Dungeon Crawler"
    case puzzle          = "Puzzle"
    case shootEmUp       = "Shoot 'Em Up"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .platformer:     return "rectangle.stack.fill"
        case .topDownRPG:     return "map.fill"
        case .dungeonCrawler: return "diamond.fill"
        case .puzzle:         return "puzzlepiece.fill"
        case .shootEmUp:      return "airplane"
        }
    }

    var description: String {
        switch self {
        case .platformer:     return "Side-scrolling platform game"
        case .topDownRPG:     return "Birds-eye view RPG with exploration"
        case .dungeonCrawler: return "Grid-based dungeon exploration"
        case .puzzle:         return "Tile-based puzzle mechanics"
        case .shootEmUp:      return "Fast-paced shooting action"
        }
    }
}

enum SpriteResolution: Int, Codable, CaseIterable, Identifiable {
    case r8   = 8
    case r16  = 16
    case r32  = 32
    case r48  = 48
    case r64  = 64
    case r128 = 128

    var id: Int { rawValue }
    var displayName: String { "\(rawValue)×\(rawValue)" }
}

enum OutlineStyle: String, Codable, CaseIterable {
    case black   = "Black"
    case colored = "Colored"
    case none    = "None"
}

enum ShadingStyle: String, Codable, CaseIterable {
    case flat     = "Flat"
    case cel2     = "2-Tone Cel"
    case cel3     = "3-Tone Cel"
    case gradient = "Gradient"
    case dithered = "Dithered"
}

enum ProportionStyle: String, Codable, CaseIterable {
    case chibi     = "Chibi (2-heads)"
    case standard  = "Standard (3-heads)"
    case realistic = "Realistic"
}

enum LightDirection: String, Codable, CaseIterable {
    case topLeft  = "Top-Left"
    case top      = "Top"
    case topRight = "Top-Right"
}

enum AnimationLevel: String, Codable, CaseIterable {
    case staticOnly = "Static"
    case basic      = "Basic (2-4 frames)"
    case full       = "Full Animation"
}

enum DrawingToolType: String, CaseIterable, Identifiable {
    case pencil, eraser, fill, eyedropper, line, rectangle

    var id: String { rawValue }

    var systemImage: String {
        switch self {
        case .pencil:    return "pencil"
        case .eraser:    return "eraser"
        case .fill:      return "drop.fill"
        case .eyedropper: return "eyedropper"
        case .line:      return "line.diagonal"
        case .rectangle: return "rectangle"
        }
    }

    var displayName: String { rawValue.capitalized }
}
