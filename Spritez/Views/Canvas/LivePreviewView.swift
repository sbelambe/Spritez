import SwiftUI

struct LivePreviewView: View {
    let canvasState: CanvasState
    let renderTick: Int
    var tilePreview: Bool = false

    private var thumbnail: UIImage? {
        guard let frame = canvasState.activeFrame else { return nil }
        return LayerCompositor.thumbnail(
            frame: frame,
            width: canvasState.canvasWidth,
            height: canvasState.canvasHeight
        )
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(tilePreview ? "Tile Preview" : "Preview")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                Spacer()
                Text("\(canvasState.canvasWidth)×\(canvasState.canvasHeight)")
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }

            ZStack {
                CheckerboardBackground(tileSize: 4)

                if tilePreview {
                    TileGrid(image: thumbnail)
                } else {
                    SinglePreview(image: thumbnail)
                }
            }
            .frame(width: 144, height: 144)
            .clipShape(RoundedRectangle(cornerRadius: 6))
            .overlay(
                RoundedRectangle(cornerRadius: 6)
                    .stroke(Color(.separator), lineWidth: 0.5)
            )
        }
        .padding(8)
        .background(.ultraThinMaterial, in: .rect(cornerRadius: 10))
    }
}

// MARK: - Single 1× preview

private struct SinglePreview: View {
    let image: UIImage?

    var body: some View {
        if let img = image {
            Image(uiImage: img)
                .interpolation(.none)
                .resizable()
                .aspectRatio(contentMode: .fit)
        }
    }
}

// MARK: - 3×3 tile grid preview

private struct TileGrid: View {
    let image: UIImage?

    var body: some View {
        if let img = image {
            VStack(spacing: 0) {
                ForEach(0..<3, id: \.self) { _ in
                    HStack(spacing: 0) {
                        ForEach(0..<3, id: \.self) { _ in
                            Image(uiImage: img)
                                .interpolation(.none)
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                                .frame(width: 48, height: 48)
                                .clipped()
                        }
                    }
                }
            }
        }
    }
}

// MARK: - Checkerboard background

private struct CheckerboardBackground: View {
    let tileSize: CGFloat

    var body: some View {
        Canvas { ctx, size in
            for row in 0..<Int(size.height / tileSize) + 1 {
                for col in 0..<Int(size.width / tileSize) + 1 {
                    let c: Color = (row + col) % 2 == 0
                        ? .gray.opacity(0.35)
                        : .gray.opacity(0.15)
                    ctx.fill(
                        Path(CGRect(x: CGFloat(col) * tileSize, y: CGFloat(row) * tileSize,
                                    width: tileSize, height: tileSize)),
                        with: .color(c)
                    )
                }
            }
        }
    }
}
