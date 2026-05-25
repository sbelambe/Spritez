import Foundation
import CoreGraphics

// Translates raw touch/pointer coordinates into tool operations.
final class DrawingEngine {
    private var lastPixelPoint: PixelPoint?

    func touchBegan(at screenPoint: CGPoint, state: CanvasState) {
        guard let pixelPoint = state.canvasPoint(from: screenPoint),
              let context    = state.toolContext() else { return }
        lastPixelPoint = pixelPoint
        state.currentTool.beginStroke(at: pixelPoint, context: context)
        applySymmetry(for: [pixelPoint], state: state, context: context)
        handleEyedropper(state: state)
    }

    func touchMoved(to screenPoint: CGPoint, state: CanvasState) {
        guard let pixelPoint = state.canvasPoint(from: screenPoint),
              let context    = state.toolContext() else { return }
        let from = lastPixelPoint ?? pixelPoint
        guard from != pixelPoint else { return }
        state.currentTool.continueStroke(from: from, to: pixelPoint, context: context)
        // Mirror the full Bresenham segment for symmetry.
        if state.symmetryMode != .none {
            let pts = bresenhamLine(from: from, to: pixelPoint)
            applySymmetry(for: pts, state: state, context: context)
        }
        lastPixelPoint = pixelPoint
        handleEyedropper(state: state)
    }

    func touchEnded(state: CanvasState) {
        guard let context = state.toolContext() else { return }
        state.currentTool.endStroke(context: context)
        lastPixelPoint = nil
    }

    // MARK: - Symmetry

    private func applySymmetry(for points: [PixelPoint], state: CanvasState, context: ToolContext) {
        guard state.symmetryMode != .none else { return }
        let color = state.activeTool == .eraser ? PixelColor.clear : context.effectiveColor
        for pt in points {
            for mirrored in state.mirroredPoints(for: pt) {
                paintDirect(at: mirrored, color: color, context: context)
            }
        }
    }

    private func paintDirect(at point: PixelPoint, color: PixelColor, context: ToolContext) {
        guard let layer = context.layer else { return }
        let old = layer.pixel(x: point.x, y: point.y)
        guard old != color else { return }
        layer.setPixel(x: point.x, y: point.y, color: color)
        context.undoStack.record(PixelChange(
            x: point.x, y: point.y,
            layerIndex: context.layerIndex,
            oldColor: old, newColor: color
        ))
    }

    // MARK: - Eyedropper

    private func handleEyedropper(state: CanvasState) {
        if state.activeTool == .eyedropper,
           let color = (state.currentTool as? EyedropperTool)?.pickedColor,
           color != .clear {
            state.primaryColor = color
        }
    }
}

