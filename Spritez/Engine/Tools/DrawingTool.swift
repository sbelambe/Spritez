import Foundation
import CoreGraphics

// Context passed to every tool operation.
struct ToolContext {
    let frame: SpriteFrame
    let layerIndex: Int
    let color: PixelColor
    let undoStack: UndoStack
    /// 0.0 = transparent, 1.0 = fully opaque (Apple Pencil pressure).
    let pressure: Float

    init(frame: SpriteFrame, layerIndex: Int, color: PixelColor,
         undoStack: UndoStack, pressure: Float = 1.0) {
        self.frame      = frame
        self.layerIndex = layerIndex
        self.color      = color
        self.undoStack  = undoStack
        self.pressure   = pressure
    }

    var layer: PixelLayer? { frame.layers[safe: layerIndex] }

    /// Color with pressure applied to the alpha channel.
    var effectiveColor: PixelColor {
        guard pressure < 0.999 else { return color }
        let a = UInt8(Float(color.a) * max(0.1, pressure))
        return PixelColor(r: color.r, g: color.g, b: color.b, a: a)
    }
}

protocol DrawingTool {
    func beginStroke(at point: PixelPoint, context: ToolContext)
    func continueStroke(from: PixelPoint, to: PixelPoint, context: ToolContext)
    func endStroke(context: ToolContext)
    /// Return a picked color if the tool is an eyedropper, else nil.
    var pickedColor: PixelColor? { get }
}

extension DrawingTool {
    var pickedColor: PixelColor? { nil }
}

struct PixelPoint: Equatable {
    let x: Int
    let y: Int
}

// Bresenham line iterator — yields all pixel coords between two points.
func bresenhamLine(from p0: PixelPoint, to p1: PixelPoint) -> [PixelPoint] {
    var points: [PixelPoint] = []
    var x0 = p0.x, y0 = p0.y
    let x1 = p1.x, y1 = p1.y
    let dx = abs(x1 - x0), dy = abs(y1 - y0)
    let sx = x0 < x1 ? 1 : -1
    let sy = y0 < y1 ? 1 : -1
    var err = dx - dy
    while true {
        points.append(PixelPoint(x: x0, y: y0))
        if x0 == x1 && y0 == y1 { break }
        let e2 = 2 * err
        if e2 > -dy { err -= dy; x0 += sx }
        if e2 <  dx { err += dx; y0 += sy }
    }
    return points
}

// Array safe subscript used throughout the engine.
extension Array {
    subscript(safe index: Int) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}
