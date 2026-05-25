import Foundation

final class PencilTool: DrawingTool {

    func beginStroke(at point: PixelPoint, context: ToolContext) {
        context.undoStack.beginStroke()
        paint(point: point, context: context)
    }

    func continueStroke(from: PixelPoint, to: PixelPoint, context: ToolContext) {
        let points = bresenhamLine(from: from, to: to)
        for p in points { paint(point: p, context: context) }
    }

    func endStroke(context: ToolContext) {
        context.undoStack.commitStroke()
    }

    private func paint(point: PixelPoint, context: ToolContext) {
        guard let layer = context.layer else { return }
        let color = context.effectiveColor
        let old   = layer.pixel(x: point.x, y: point.y)
        guard old != color else { return }
        layer.setPixel(x: point.x, y: point.y, color: color)
        context.undoStack.record(PixelChange(
            x: point.x, y: point.y,
            layerIndex: context.layerIndex,
            oldColor: old, newColor: color
        ))
    }
}
