import Foundation

final class EyedropperTool: DrawingTool {
    private(set) var pickedColor: PixelColor?

    func beginStroke(at point: PixelPoint, context: ToolContext) {
        pickedColor = context.layer?.pixel(x: point.x, y: point.y)
    }

    func continueStroke(from: PixelPoint, to: PixelPoint, context: ToolContext) {
        pickedColor = context.layer?.pixel(x: to.x, y: to.y)
    }

    func endStroke(context: ToolContext) {}
}
