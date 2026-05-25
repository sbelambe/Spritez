import SwiftUI
import UIKit

struct DrawingCanvasView: View {
    let sprite: Sprite
    let project: SpriteProject
    let store: ProjectStore
    @Environment(\.dismiss) private var dismiss

    @State private var canvasState = CanvasState()
    @State private var renderTick = 0
    @State private var showLayersPanel = true
    @State private var showTimeline = true
    @State private var showExportSheet = false
    @State private var exportURL: URL?
    @State private var showSymmetryMenu = false
    @State private var showExportOptions = false

    var body: some View {
        GeometryReader { geo in
            ZStack {
                Color(.systemBackground).ignoresSafeArea()

                if geo.size.width > 600 {
                    ipadLayout
                } else {
                    iphoneLayout(height: geo.size.height)
                }
            }
        }
        .navigationTitle(sprite.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { canvasToolbar }
        .onAppear { configureState() }
        .sheet(isPresented: $showExportSheet) {
            if let url = exportURL {
                ShareSheet(url: url)
            }
        }
        .confirmationDialog("Export", isPresented: $showExportOptions, titleVisibility: .visible) {
            Button("Export current frame (PNG)") { exportCurrentFrame() }
            Button("Export sprite sheet (PNG + JSON)") { exportSpriteSheet() }
            Button("Cancel", role: .cancel) {}
        }
    }

    // MARK: - Layouts

    private var ipadLayout: some View {
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                // Left: tool palette
                toolPaletteColumn

                // Center: Metal canvas
                VStack(spacing: 0) {
                    PixelCanvasView(canvasState: canvasState, onStrokeCommitted: bump)
                        .ignoresSafeArea(edges: .bottom)

                    if showTimeline {
                        AnimationTimelineView(
                            canvasState: canvasState,
                            project: project,
                            store: store,
                            onFrameChanged: bump
                        )
                    }
                }

                // Right: color + layers + preview
                rightPanelColumn
            }
        }
    }

    private var toolPaletteColumn: some View {
        VStack {
            Spacer()
            ToolPaletteView(
                activeTool: $canvasState.activeTool,
                onUndo: { canvasState.undo(); bump() },
                onRedo: { canvasState.redo(); bump() },
                canUndo: canvasState.undoStack.canUndo,
                canRedo: canvasState.undoStack.canRedo,
                showGrid: $canvasState.showGrid
            )
            Spacer()
        }
        .padding(.leading, 8)
    }

    private var rightPanelColumn: some View {
        VStack(spacing: 12) {
            LivePreviewView(
                canvasState: canvasState,
                renderTick: renderTick,
                tilePreview: canvasState.tilePreview
            )

            ColorPaletteView(
                palette: project.palette,
                primaryColor: $canvasState.primaryColor,
                secondaryColor: $canvasState.secondaryColor
            )

            if showLayersPanel {
                LayersPanelView(
                    frame: canvasState.activeFrame,
                    activeLayerIndex: $canvasState.activeLayerIndex
                ) { bump() }
            }

            Spacer()
        }
        .frame(width: 160)
        .padding(8)
    }

    private func iphoneLayout(height: CGFloat) -> some View {
        VStack(spacing: 0) {
            PixelCanvasView(canvasState: canvasState, onStrokeCommitted: bump)
                .frame(maxWidth: .infinity)
                .frame(height: height * 0.52)

            if showTimeline {
                AnimationTimelineView(
                    canvasState: canvasState,
                    project: project,
                    store: store,
                    onFrameChanged: bump
                )
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 16) {
                    HStack(spacing: 4) {
                        ForEach(DrawingToolType.allCases) { tool in
                            Button { canvasState.activeTool = tool } label: {
                                Image(systemName: tool.systemImage)
                                    .frame(width: 40, height: 40)
                                    .background(
                                        canvasState.activeTool == tool
                                            ? Color.accentColor
                                            : Color(.secondarySystemGroupedBackground),
                                        in: .rect(cornerRadius: 8))
                                    .foregroundStyle(canvasState.activeTool == tool ? .white : .primary)
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    Divider().frame(height: 40)

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 4) {
                            ForEach(project.palette.colors.indices, id: \.self) { i in
                                ColorSwatch(
                                    color: project.palette.colors[i], size: 36,
                                    isActive: canvasState.primaryColor == project.palette.colors[i]
                                )
                                .onTapGesture { canvasState.primaryColor = project.palette.colors[i] }
                            }
                        }
                    }
                }
                .padding(.horizontal)
            }
            .frame(height: 56)
            .background(.ultraThinMaterial)
        }
    }

    // MARK: - Toolbar

    @ToolbarContentBuilder
    private var canvasToolbar: some ToolbarContent {
        ToolbarItem(placement: .navigationBarLeading) {
            Button("Done") {
                store.save(project)
                dismiss()
            }
        }
        ToolbarItem(placement: .navigationBarTrailing) {
            HStack(spacing: 10) {
                // Undo / Redo
                Button { canvasState.undo(); bump() } label: {
                    Image(systemName: "arrow.uturn.backward")
                }
                .disabled(!canvasState.undoStack.canUndo)

                Button { canvasState.redo(); bump() } label: {
                    Image(systemName: "arrow.uturn.forward")
                }
                .disabled(!canvasState.undoStack.canRedo)

                // Symmetry picker
                Menu {
                    ForEach(SymmetryMode.allCases) { mode in
                        Button {
                            canvasState.symmetryMode = mode
                        } label: {
                            Label(mode.rawValue, systemImage: mode.systemImage)
                        }
                    }
                } label: {
                    Image(systemName: canvasState.symmetryMode == .none
                          ? "line.diagonal" : canvasState.symmetryMode.systemImage)
                    .foregroundStyle(canvasState.symmetryMode == .none ? .primary : Color.accentColor)
                }
                .help("Symmetry mode: \(canvasState.symmetryMode.rawValue)")

                // Tile preview toggle
                Button {
                    canvasState.tilePreview.toggle()
                    bump()
                } label: {
                    Image(systemName: "square.grid.3x3")
                        .foregroundStyle(canvasState.tilePreview ? Color.accentColor : .primary)
                }
                .help("Tile preview")

                // Timeline toggle
                Button {
                    withAnimation { showTimeline.toggle() }
                } label: {
                    Image(systemName: "film")
                        .foregroundStyle(showTimeline ? Color.accentColor : .primary)
                }
                .help("Animation timeline")

                // Export
                Button { showExportOptions = true } label: {
                    Image(systemName: "square.and.arrow.up")
                }

                // Layers panel toggle
                Button {
                    withAnimation { showLayersPanel.toggle() }
                } label: {
                    Image(systemName: "square.stack.3d.up")
                        .foregroundStyle(showLayersPanel ? Color.accentColor : .primary)
                }
            }
        }
    }

    // MARK: - Helpers

    private func configureState() {
        canvasState.project        = project
        canvasState.activeSprite   = sprite
        canvasState.activeFrameIndex = 0
        canvasState.activeLayerIndex = 0
        canvasState.undoStack.clear()
    }

    private func bump() {
        renderTick += 1
    }

    private func exportCurrentFrame() {
        guard let frame = canvasState.activeFrame else { return }
        let w = canvasState.canvasWidth, h = canvasState.canvasHeight
        guard let data = try? PNGExporter.exportFrame(frame, width: w, height: h, scale: 4),
              let url  = try? PNGExporter.saveToTemp(data, name: sprite.name) else { return }
        exportURL = url
        showExportSheet = true
    }

    private func exportSpriteSheet() {
        guard let pngData = try? PNGExporter.exportSheet(sprite, scale: 4) else { return }
        let meta = PNGExporter.sheetMetadata(sprite: sprite)
        guard let jsonData = try? JSONEncoder().encode(meta) else { return }

        // Save both files and share the PNG; JSON lands beside it.
        let base = sprite.name.replacingOccurrences(of: " ", with: "_")
        guard let pngURL = try? PNGExporter.saveToTemp(pngData, name: base + "_sheet"),
              let jsonURL = try? PNGExporter.saveToTempData(jsonData, name: base + "_sheet", ext: "json")
        else { return }

        exportURL = pngURL
        _ = jsonURL   // both files go to the same temp dir; share sheet picks up png
        showExportSheet = true
    }
}

// MARK: - Share sheet wrapper

private struct ShareSheet: UIViewControllerRepresentable {
    let url: URL

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: [url], applicationActivities: nil)
    }

    func updateUIViewController(_ vc: UIActivityViewController, context: Context) {}
}
