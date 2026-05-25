import SwiftUI

struct AnimationTimelineView: View {
    @Bindable var canvasState: CanvasState
    let project: SpriteProject
    let store: ProjectStore
    var onFrameChanged: () -> Void

    @State private var editingFrameIndex: Int?
    @State private var draftDuration = ""

    private var frames: [SpriteFrame] { canvasState.activeSprite?.frames ?? [] }

    var body: some View {
        VStack(spacing: 0) {
            Divider()
            HStack(spacing: 0) {
                frameControls
                Divider().frame(height: 52)
                frameStrip
            }
            .frame(height: 72)
            .background(.bar)
        }
    }

    // MARK: Left controls

    private var frameControls: some View {
        HStack(spacing: 6) {
            Button {
                canvasState.addFrame()
                store.save(project)
                onFrameChanged()
            } label: {
                Image(systemName: "plus")
                    .frame(width: 28, height: 28)
            }
            .disabled(canvasState.activeSprite == nil)
            .help("Add frame")

            Button {
                canvasState.duplicateActiveFrame()
                store.save(project)
                onFrameChanged()
            } label: {
                Image(systemName: "doc.on.doc")
                    .frame(width: 28, height: 28)
            }
            .disabled(canvasState.frameCount == 0)
            .help("Duplicate frame")

            Button(role: .destructive) {
                canvasState.removeActiveFrame()
                store.save(project)
                onFrameChanged()
            } label: {
                Image(systemName: "trash")
                    .frame(width: 28, height: 28)
            }
            .disabled(canvasState.frameCount <= 1)
            .help("Delete frame")

            Divider().frame(height: 24)

            Toggle(isOn: $canvasState.showOnionSkin) {
                Image(systemName: "circle.lefthalf.filled")
            }
            .toggleStyle(.button)
            .tint(.purple)
            .help("Toggle onion skin")

            if canvasState.showOnionSkin {
                Slider(value: $canvasState.onionSkinOpacity, in: 0.1...0.7)
                    .frame(width: 56)
                    .tint(.purple)
            }
        }
        .buttonStyle(.plain)
        .padding(.horizontal, 10)
    }

    // MARK: Frame strip

    private var frameStrip: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 4) {
                ForEach(Array(frames.enumerated()), id: \.offset) { idx, frame in
                    FrameThumbView(
                        frame: frame,
                        index: idx,
                        width: canvasState.canvasWidth,
                        height: canvasState.canvasHeight,
                        isActive: idx == canvasState.activeFrameIndex,
                        isEditing: editingFrameIndex == idx,
                        draftDuration: $draftDuration,
                        onSelect: {
                            editingFrameIndex = nil
                            canvasState.activeFrameIndex = idx
                            onFrameChanged()
                        },
                        onTapDuration: {
                            editingFrameIndex = idx
                            draftDuration = String(frame.durationMs)
                        },
                        onCommitDuration: { ms in
                            frame.durationMs = ms
                            store.save(project)
                            editingFrameIndex = nil
                        }
                    )
                }
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 8)
        }
    }
}

// MARK: - Individual frame thumbnail

private struct FrameThumbView: View {
    let frame: SpriteFrame
    let index: Int
    let width: Int
    let height: Int
    let isActive: Bool
    let isEditing: Bool
    @Binding var draftDuration: String
    let onSelect: () -> Void
    let onTapDuration: () -> Void
    let onCommitDuration: (Int) -> Void

    var body: some View {
        VStack(spacing: 2) {
            thumbnailBox
            durationLabel
        }
    }

    private var thumbnailBox: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 4)
                .fill(isActive
                      ? Color.accentColor.opacity(0.15)
                      : Color(.secondarySystemGroupedBackground))
                .overlay(
                    RoundedRectangle(cornerRadius: 4)
                        .stroke(isActive ? Color.accentColor : Color.clear, lineWidth: 1.5)
                )

            Group {
                if let img = LayerCompositor.thumbnail(frame: frame, width: width, height: height) {
                    Image(uiImage: img)
                        .interpolation(.none)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .padding(3)
                } else {
                    Image(systemName: "square.dashed")
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                }
            }

            // Frame index badge
            Text("\(index + 1)")
                .font(.system(size: 8, weight: .semibold))
                .foregroundStyle(isActive ? Color.accentColor : .secondary)
                .padding(2)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        }
        .frame(width: 44, height: 44)
        .onTapGesture(perform: onSelect)
    }

    @ViewBuilder
    private var durationLabel: some View {
        if isEditing {
            TextField("ms", text: $draftDuration)
                .font(.system(size: 9))
                .multilineTextAlignment(.center)
                .frame(width: 44)
                .textFieldStyle(.roundedBorder)
                .keyboardType(.numberPad)
                .submitLabel(.done)
                .onSubmit { commitDuration() }
        } else {
            Text("\(frame.durationMs)ms")
                .font(.system(size: 9))
                .foregroundStyle(.secondary)
                .onTapGesture(perform: onTapDuration)
        }
    }

    private func commitDuration() {
        if let ms = Int(draftDuration), ms > 0 {
            onCommitDuration(ms)
        } else {
            onCommitDuration(frame.durationMs)
        }
    }
}
