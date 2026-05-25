import Foundation

struct ColorPalette: Codable, Identifiable, Hashable {
    var id: UUID
    var name: String
    var colors: [PixelColor]
    var isLocked: Bool

    init(id: UUID = UUID(), name: String, colors: [PixelColor], isLocked: Bool = false) {
        self.id       = id
        self.name     = name
        self.colors   = colors
        self.isLocked = isLocked
    }

    mutating func addColor(_ color: PixelColor) {
        guard !isLocked, !colors.contains(color) else { return }
        colors.append(color)
    }

    mutating func removeColor(at index: Int) {
        guard !isLocked, colors.indices.contains(index) else { return }
        colors.remove(at: index)
    }
}

// MARK: - Preset Palettes

extension ColorPalette {
    static let pico8 = ColorPalette(
        name: "PICO-8",
        colors: [
            PixelColor(hex: "#000000"), PixelColor(hex: "#1D2B53"), PixelColor(hex: "#7E2553"), PixelColor(hex: "#008751"),
            PixelColor(hex: "#AB5236"), PixelColor(hex: "#5F574F"), PixelColor(hex: "#C2C3C7"), PixelColor(hex: "#FFF1E8"),
            PixelColor(hex: "#FF004D"), PixelColor(hex: "#FFA300"), PixelColor(hex: "#FFEC27"), PixelColor(hex: "#00E436"),
            PixelColor(hex: "#29ADFF"), PixelColor(hex: "#83769C"), PixelColor(hex: "#FF77A8"), PixelColor(hex: "#FFCCAA"),
        ],
        isLocked: true
    )

    static let gameboy = ColorPalette(
        name: "Game Boy",
        colors: [
            PixelColor(hex: "#0F380F"), PixelColor(hex: "#306230"),
            PixelColor(hex: "#8BAC0F"), PixelColor(hex: "#9BBC0F"),
        ],
        isLocked: true
    )

    static let oneBit = ColorPalette(
        name: "1-Bit",
        colors: [PixelColor(hex: "#000000"), PixelColor(hex: "#FFFFFF")],
        isLocked: true
    )

    static let sweetie16 = ColorPalette(
        name: "Sweetie 16",
        colors: [
            PixelColor(hex: "#1A1C2C"), PixelColor(hex: "#5D275D"), PixelColor(hex: "#B13E53"), PixelColor(hex: "#EF7D57"),
            PixelColor(hex: "#FFCD75"), PixelColor(hex: "#A7F070"), PixelColor(hex: "#38B764"), PixelColor(hex: "#257179"),
            PixelColor(hex: "#29366F"), PixelColor(hex: "#3B5DC9"), PixelColor(hex: "#41A6F6"), PixelColor(hex: "#73EFF7"),
            PixelColor(hex: "#F4F4F4"), PixelColor(hex: "#94B0C2"), PixelColor(hex: "#566C86"), PixelColor(hex: "#333C57"),
        ],
        isLocked: true
    )

    static let allPresets: [ColorPalette] = [.pico8, .sweetie16, .gameboy, .oneBit]

    // Generates a shade ramp from a base color using hue-shifted shadows/highlights.
    static func shadeRamp(base: PixelColor, steps: Int) -> [PixelColor] {
        guard steps >= 2 else { return [base] }
        var colors: [PixelColor] = []
        // Convert to HSB-like values for shifting
        let rf = Float(base.r) / 255
        let gf = Float(base.g) / 255
        let bf = Float(base.b) / 255
        let maxC = max(rf, gf, bf)
        let minC = min(rf, gf, bf)
        let brightness = maxC

        for i in 0..<steps {
            let t = Float(i) / Float(steps - 1) // 0 = darkest, 1 = lightest
            let bMod = minC + t * (1.0 - minC) * brightness + t * 0.2 - 0.1
            let clamp = { (v: Float) -> UInt8 in UInt8(min(255, max(0, Int(v * 255))) ) }
            // Shift shadows toward cool-blue, highlights toward warm-yellow
            let cool: Float = (1 - t) * 0.15
            let warm: Float = t * 0.15
            let r = clamp(Float(base.r)/255 * bMod + warm - cool * 0.5)
            let g = clamp(Float(base.g)/255 * bMod)
            let b = clamp(Float(base.b)/255 * bMod + cool - warm * 0.3)
            colors.append(PixelColor(r: r, g: g, b: b))
        }
        return colors
    }
}
