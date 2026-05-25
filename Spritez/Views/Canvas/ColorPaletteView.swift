import SwiftUI

struct ColorPaletteView: View {
    let palette: ColorPalette
    @Binding var primaryColor: PixelColor
    @Binding var secondaryColor: PixelColor

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Active color swatches
            HStack(spacing: 8) {
                VStack(spacing: 2) {
                    Text("FG").font(.caption2).foregroundStyle(.secondary)
                    ColorSwatch(color: primaryColor, size: 32, isActive: true)
                }
                VStack(spacing: 2) {
                    Text("BG").font(.caption2).foregroundStyle(.secondary)
                    ColorSwatch(color: secondaryColor, size: 32, isActive: false)
                        .onTapGesture {
                            // Swap primary/secondary
                            let tmp = primaryColor
                            primaryColor = secondaryColor
                            secondaryColor = tmp
                        }
                }
                Spacer()
                VStack(spacing: 2) {
                    Text("Swap").font(.caption2).foregroundStyle(.secondary)
                    Button {
                        let tmp = primaryColor
                        primaryColor = secondaryColor
                        secondaryColor = tmp
                    } label: {
                        Image(systemName: "arrow.left.arrow.right")
                            .font(.caption)
                            .frame(width: 28, height: 28)
                            .background(Color(.secondarySystemGroupedBackground), in: .rect(cornerRadius: 6))
                    }
                    .buttonStyle(.plain)
                }
            }

            Divider()

            Text(palette.name)
                .font(.caption.bold())
                .foregroundStyle(.secondary)

            LazyVGrid(columns: [GridItem(.adaptive(minimum: 24))], spacing: 4) {
                ForEach(palette.colors.indices, id: \.self) { i in
                    ColorSwatch(color: palette.colors[i], size: 24, isActive: primaryColor == palette.colors[i])
                        .onTapGesture {
                            primaryColor = palette.colors[i]
                        }
                }
            }
        }
        .padding(10)
        .background(.ultraThinMaterial, in: .rect(cornerRadius: 12))
    }
}

struct ColorSwatch: View {
    let color: PixelColor
    let size: CGFloat
    var isActive: Bool = false

    var body: some View {
        ZStack {
            // Checkerboard for transparent colors
            if color.a < 255 {
                CheckerboardBackground()
            }
            Rectangle()
                .fill(color.swiftUIColor)
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: 4))
        .overlay(
            RoundedRectangle(cornerRadius: 4)
                .stroke(isActive ? Color.white : Color.clear, lineWidth: 2)
                .shadow(color: isActive ? .black.opacity(0.4) : .clear, radius: 2)
        )
    }
}

private struct CheckerboardBackground: View {
    var body: some View {
        Canvas { ctx, size in
            let tile: CGFloat = 4
            for row in 0..<Int(size.height / tile) + 1 {
                for col in 0..<Int(size.width / tile) + 1 {
                    let c: Color = (row + col) % 2 == 0 ? .gray.opacity(0.4) : .white.opacity(0.6)
                    ctx.fill(Path(CGRect(x: CGFloat(col) * tile, y: CGFloat(row) * tile,
                                        width: tile, height: tile)), with: .color(c))
                }
            }
        }
    }
}
