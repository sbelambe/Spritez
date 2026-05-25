import Foundation

struct PixelChange {
    let x: Int
    let y: Int
    let layerIndex: Int
    let oldColor: PixelColor
    let newColor: PixelColor
}

final class UndoStack {
    private var undoHistory: [[PixelChange]] = []
    private var redoHistory: [[PixelChange]] = []
    private var currentStroke: [PixelChange] = []
    private var isRecording = false

    private let maxSteps = 50

    var canUndo: Bool { !undoHistory.isEmpty }
    var canRedo: Bool { !redoHistory.isEmpty }

    func beginStroke() {
        currentStroke = []
        isRecording = true
    }

    func record(_ change: PixelChange) {
        guard isRecording else { return }
        currentStroke.append(change)
    }

    func commitStroke() {
        guard isRecording, !currentStroke.isEmpty else {
            isRecording = false
            return
        }
        isRecording = false
        undoHistory.append(currentStroke)
        redoHistory.removeAll()
        if undoHistory.count > maxSteps { undoHistory.removeFirst() }
        currentStroke = []
    }

    func cancelStroke() {
        isRecording = false
        currentStroke = []
    }

    // Returns true if there was something to undo.
    func undo(on frame: SpriteFrame) -> Bool {
        guard !undoHistory.isEmpty else { return false }
        let changes = undoHistory.removeLast()
        redoHistory.append(changes)
        for change in changes.reversed() {
            guard frame.layers.indices.contains(change.layerIndex) else { continue }
            frame.layers[change.layerIndex].setPixel(x: change.x, y: change.y, color: change.oldColor)
        }
        return true
    }

    func redo(on frame: SpriteFrame) -> Bool {
        guard !redoHistory.isEmpty else { return false }
        let changes = redoHistory.removeLast()
        undoHistory.append(changes)
        for change in changes {
            guard frame.layers.indices.contains(change.layerIndex) else { continue }
            frame.layers[change.layerIndex].setPixel(x: change.x, y: change.y, color: change.newColor)
        }
        return true
    }

    func clear() {
        undoHistory.removeAll()
        redoHistory.removeAll()
        currentStroke = []
        isRecording = false
    }
}
