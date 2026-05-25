import Foundation
import Observation
import CoreGraphics

enum SymmetryMode: String, CaseIterable, Identifiable {
    case none       = "None"
    case horizontal = "Horizontal"
    case vertical   = "Vertical"
    case both       = "Both"
    var id: String { rawValue }

    var systemImage: String {
        switch self {
        case .none:       return "line.diagonal"
        case .horizontal: return "arrow.left.and.right"
        case .vertical:   return "arrow.up.and.down"
        case .both:       return "arrow.up.left.and.arrow.down.right"
        }
    }
}

@Observable
final class CanvasState {
    // Active content
    var project: SpriteProject?
    var activeSprite: Sprite?
    var activeFrameIndex: Int = 0
    var activeLayerIndex: Int = 0

    // Tool state
    var activeTool: DrawingToolType = .pencil
    var primaryColor: PixelColor = PixelColor(hex: "#000000")
    var secondaryColor: PixelColor = .clear

    // Viewport state
    var zoom: Float = 8.0
    var panX: Float = 0
    var panY: Float = 0
    var showGrid: Bool = true

    // Phase 2 / 3 additions
    var symmetryMode: SymmetryMode = .none
    var showOnionSkin: Bool = false
    var onionSkinOpacity: Float = 0.3
    var tilePreview: Bool = false

    // Apple Pencil state (Phase 3)
    var pencilPressureEnabled: Bool = true
    var currentPressure: Float = 1.0
    /// Pixel under the pencil hover (nil when not hovering).
    var hoverPixel: PixelPoint?

    // Undo/redo
    let undoStack = UndoStack()

    // Tool instances (one per type, reused across strokes)
    private let pencilTool     = PencilTool()
    private let eraserTool     = EraserTool()
    private let fillTool       = FillTool()
    private let eyedropperTool = EyedropperTool()

    var currentTool: any DrawingTool {
        switch activeTool {
        case .pencil:      return pencilTool
        case .eraser:      return eraserTool
        case .fill:        return fillTool
        case .eyedropper:  return eyedropperTool
        default:           return pencilTool
        }
    }

    var activeFrame: SpriteFrame? {
        activeSprite?.frames[safe: activeFrameIndex]
    }

    var previousFrame: SpriteFrame? {
        guard activeFrameIndex > 0 else { return nil }
        return activeSprite?.frames[safe: activeFrameIndex - 1]
    }

    var nextFrame: SpriteFrame? {
        activeSprite?.frames[safe: activeFrameIndex + 1]
    }

    var activeLayer: PixelLayer? {
        activeFrame?.layers[safe: activeLayerIndex]
    }

    var canvasWidth: Int  { activeSprite?.width  ?? 16 }
    var canvasHeight: Int { activeSprite?.height ?? 16 }

    var frameCount: Int { activeSprite?.frames.count ?? 0 }

    // MARK: - Coordinate conversion

    func canvasPoint(from screenPoint: CGPoint) -> PixelPoint? {
        let cx = Int(floor((Float(screenPoint.x) - panX) / zoom))
        let cy = Int(floor((Float(screenPoint.y) - panY) / zoom))
        guard cx >= 0, cx < canvasWidth, cy >= 0, cy < canvasHeight else { return nil }
        return PixelPoint(x: cx, y: cy)
    }

    // MARK: - Viewport

    func centerCanvas(viewportSize: CGSize) {
        let canvasPixelW = Float(canvasWidth)  * zoom
        let canvasPixelH = Float(canvasHeight) * zoom
        panX = (Float(viewportSize.width)  - canvasPixelW) / 2
        panY = (Float(viewportSize.height) - canvasPixelH) / 2
    }

    func applyZoom(_ factor: Float, around anchor: CGPoint) {
        let newZoom = min(64, max(1, zoom * factor))
        let ax = Float(anchor.x), ay = Float(anchor.y)
        panX = ax - (ax - panX) * (newZoom / zoom)
        panY = ay - (ay - panY) * (newZoom / zoom)
        zoom = newZoom
    }

    // MARK: - Tool context

    func toolContext() -> ToolContext? {
        guard let frame = activeFrame else { return nil }
        let pressure = (pencilPressureEnabled && activeTool == .pencil) ? currentPressure : 1.0
        return ToolContext(frame: frame, layerIndex: activeLayerIndex,
                           color: primaryColor, undoStack: undoStack, pressure: pressure)
    }

    // MARK: - Undo / redo

    func undo() {
        guard let frame = activeFrame else { return }
        _ = undoStack.undo(on: frame)
    }

    func redo() {
        guard let frame = activeFrame else { return }
        _ = undoStack.redo(on: frame)
    }

    // MARK: - Symmetry helpers

    func mirroredPoints(for point: PixelPoint) -> [PixelPoint] {
        let w = canvasWidth, h = canvasHeight
        let mx = PixelPoint(x: w - 1 - point.x, y: point.y)
        let my = PixelPoint(x: point.x,          y: h - 1 - point.y)
        let mxy = PixelPoint(x: w - 1 - point.x, y: h - 1 - point.y)
        switch symmetryMode {
        case .none:       return []
        case .horizontal: return [mx]
        case .vertical:   return [my]
        case .both:       return [mx, my, mxy]
        }
    }

    // MARK: - Frame management

    func addFrame() {
        guard let sprite = activeSprite else { return }
        sprite.addFrame()
        activeFrameIndex = sprite.frames.count - 1
    }

    func removeActiveFrame() {
        guard let sprite = activeSprite, sprite.frames.count > 1 else { return }
        sprite.removeFrame(at: activeFrameIndex)
        activeFrameIndex = max(0, activeFrameIndex - 1)
    }

    func duplicateActiveFrame() {
        guard let sprite = activeSprite else { return }
        sprite.duplicateFrame(at: activeFrameIndex)
        activeFrameIndex += 1
    }
}
