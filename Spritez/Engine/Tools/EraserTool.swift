import Foundation

final class EraserTool: DrawingTool {
    func beginStroke(at point: PixelPoint, context: ToolContext) {
        context.undoStack.beginStroke()
        erase(point: point, context: context)
    }

    func continueStroke(from: PixelPoint, to: PixelPoint, context: ToolContext) {
        let points = bresenhamLine(from: from, to: to)
        for p in points { erase(point: p, context: context) }
    }

    func endStroke(context: ToolContext) {
        context.undoStack.commitStroke()
    }

    private func erase(point: PixelPoint, context: ToolContext) {
        guard let layer = context.layer else { return }
        let old = layer.pixel(x: point.x, y: point.y)
        guard old != .clear else { return }
        layer.setPixel(x: point.x, y: point.y, color: .clear)
        context.undoStack.record(PixelChange(
            x: point.x, y: point.y,
            layerIndex: context.layerIndex,
            oldColor: old, newColor: .clear
        ))
    }
}
