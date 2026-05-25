import Foundation

final class FillTool: DrawingTool {
    func beginStroke(at point: PixelPoint, context: ToolContext) {
        context.undoStack.beginStroke()
        floodFill(at: point, context: context)
        context.undoStack.commitStroke()
    }

    func continueStroke(from: PixelPoint, to: PixelPoint, context: ToolContext) {}
    func endStroke(context: ToolContext) {}

    private func floodFill(at origin: PixelPoint, context: ToolContext) {
        guard let layer = context.layer else { return }
        let targetColor = layer.pixel(x: origin.x, y: origin.y)
        guard targetColor != context.color else { return }

        let w = layer.width, h = layer.height
        var visited = [Bool](repeating: false, count: w * h)
        var queue = [origin]

        while !queue.isEmpty {
            let pt = queue.removeFirst()
            let idx = pt.y * w + pt.x
            guard pt.x >= 0, pt.x < w, pt.y >= 0, pt.y < h,
                  !visited[idx],
                  layer.pixel(x: pt.x, y: pt.y) == targetColor else { continue }

            visited[idx] = true
            context.undoStack.record(PixelChange(
                x: pt.x, y: pt.y,
                layerIndex: context.layerIndex,
                oldColor: targetColor, newColor: context.color
            ))
            layer.setPixel(x: pt.x, y: pt.y, color: context.color)

            queue.append(PixelPoint(x: pt.x + 1, y: pt.y))
            queue.append(PixelPoint(x: pt.x - 1, y: pt.y))
            queue.append(PixelPoint(x: pt.x, y: pt.y + 1))
            queue.append(PixelPoint(x: pt.x, y: pt.y - 1))
        }
    }
}
