import SwiftUI

struct ToolPaletteView: View {
    @Binding var activeTool: DrawingToolType
    let onUndo: () -> Void
    let onRedo: () -> Void
    let canUndo: Bool
    let canRedo: Bool
    @Binding var showGrid: Bool

    var body: some View {
        VStack(spacing: 4) {
            ForEach(DrawingToolType.allCases) { tool in
                ToolButton(
                    systemImage: tool.systemImage,
                    tooltip: tool.displayName,
                    isSelected: activeTool == tool
                ) {
                    activeTool = tool
                }
            }

            Divider().padding(.vertical, 4)

            ToolButton(systemImage: "arrow.uturn.backward", tooltip: "Undo", isSelected: false, isDisabled: !canUndo, action: onUndo)
            ToolButton(systemImage: "arrow.uturn.forward", tooltip: "Redo", isSelected: false, isDisabled: !canRedo, action: onRedo)

            Divider().padding(.vertical, 4)

            ToolButton(systemImage: showGrid ? "grid" : "grid.circle", tooltip: showGrid ? "Hide Grid" : "Show Grid", isSelected: showGrid) {
                showGrid.toggle()
            }
        }
        .padding(8)
        .background(.ultraThinMaterial, in: .rect(cornerRadius: 12))
    }
}

private struct ToolButton: View {
    let systemImage: String
    let tooltip: String
    var isSelected: Bool
    var isDisabled: Bool = false
    let action: () -> Void

    private var iconColor: Color {
        if isSelected  { return .white }
        if isDisabled  { return Color(.tertiaryLabel) }
        return .primary
    }

    var body: some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.system(size: 18, weight: .medium))
                .frame(width: 44, height: 44)
                .background(isSelected ? Color.accentColor : Color.clear,
                            in: .rect(cornerRadius: 8))
                .foregroundStyle(iconColor)
        }
        .buttonStyle(.plain)
        .disabled(isDisabled)
        .help(tooltip)
    }
}
