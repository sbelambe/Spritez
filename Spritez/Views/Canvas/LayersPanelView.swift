import SwiftUI

struct LayersPanelView: View {
    let frame: SpriteFrame?
    @Binding var activeLayerIndex: Int
    var onLayersChanged: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Layers").font(.caption.bold()).foregroundStyle(.secondary)
                Spacer()
                Button {
                    _ = frame?.addLayer()
                    activeLayerIndex = 0
                    onLayersChanged()
                } label: {
                    Image(systemName: "plus")
                        .font(.caption)
                        .frame(width: 24, height: 24)
                        .background(Color(.secondarySystemGroupedBackground), in: .circle)
                }
                .buttonStyle(.plain)
            }

            if let layers = frame?.layers, !layers.isEmpty {
                ForEach(layers.indices, id: \.self) { i in
                    LayerRow(
                        layer: layers[i],
                        isActive: i == activeLayerIndex,
                        canDelete: layers.count > 1
                    ) {
                        activeLayerIndex = i
                    } onDelete: {
                        frame?.removeLayer(at: i)
                        activeLayerIndex = max(0, min(activeLayerIndex, (frame?.layers.count ?? 1) - 1))
                        onLayersChanged()
                    } onVisibilityToggle: {
                        layers[i].isVisible.toggle()
                        onLayersChanged()
                    }
                }
            }
        }
        .padding(10)
        .background(.ultraThinMaterial, in: .rect(cornerRadius: 12))
    }
}

private struct LayerRow: View {
    let layer: PixelLayer
    let isActive: Bool
    let canDelete: Bool
    let onSelect: () -> Void
    let onDelete: () -> Void
    let onVisibilityToggle: () -> Void

    @State private var isEditing = false
    @State private var editedName = ""

    var body: some View {
        HStack(spacing: 6) {
            // Visibility toggle
            Button(action: onVisibilityToggle) {
                Image(systemName: layer.isVisible ? "eye" : "eye.slash")
                    .font(.caption)
                    .foregroundStyle(layer.isVisible ? .primary : .tertiary)
                    .frame(width: 20)
            }
            .buttonStyle(.plain)

            // Layer name (tap to select, double-tap to rename)
            if isEditing {
                TextField("Name", text: $editedName, onCommit: {
                    layer.name = editedName.isEmpty ? layer.name : editedName
                    isEditing = false
                })
                .font(.caption)
                .textFieldStyle(.plain)
                .onAppear { editedName = layer.name }
            } else {
                Text(layer.name)
                    .font(.caption)
                    .lineLimit(1)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .contentShape(Rectangle())
                    .onTapGesture { onSelect() }
                    .onTapGesture(count: 2) {
                        editedName = layer.name
                        isEditing = true
                    }
            }

            // Delete
            if canDelete && isActive {
                Button(action: onDelete) {
                    Image(systemName: "trash")
                        .font(.caption2)
                        .foregroundStyle(.red)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 6)
        .padding(.vertical, 4)
        .background(isActive ? Color.accentColor.opacity(0.2) : Color.clear, in: .rect(cornerRadius: 6))
        .onTapGesture { onSelect() }
    }
}
