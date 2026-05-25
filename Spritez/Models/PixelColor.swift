import Foundation
import SwiftUI

struct PixelColor: Codable, Equatable, Hashable {
    var r: UInt8
    var g: UInt8
    var b: UInt8
    var a: UInt8

    static let clear = PixelColor(r: 0, g: 0, b: 0, a: 0)
    static let black = PixelColor(r: 0, g: 0, b: 0, a: 255)
    static let white = PixelColor(r: 255, g: 255, b: 255, a: 255)

    init(r: UInt8, g: UInt8, b: UInt8, a: UInt8 = 255) {
        self.r = r; self.g = g; self.b = b; self.a = a
    }

    init(hex: String) {
        var s = hex.trimmingCharacters(in: .whitespaces).uppercased()
        if s.hasPrefix("#") { s.removeFirst() }
        var value: UInt64 = 0
        Scanner(string: s).scanHexInt64(&value)
        if s.count == 8 {
            r = UInt8((value >> 24) & 0xFF)
            g = UInt8((value >> 16) & 0xFF)
            b = UInt8((value >>  8) & 0xFF)
            a = UInt8( value        & 0xFF)
        } else {
            r = UInt8((value >> 16) & 0xFF)
            g = UInt8((value >>  8) & 0xFF)
            b = UInt8( value        & 0xFF)
            a = 255
        }
    }

    var hexString: String { String(format: "#%02X%02X%02X", r, g, b) }

    var swiftUIColor: Color {
        Color(red: Double(r)/255, green: Double(g)/255, blue: Double(b)/255, opacity: Double(a)/255)
    }

    var uiColor: UIColor {
        UIColor(red: CGFloat(r)/255, green: CGFloat(g)/255, blue: CGFloat(b)/255, alpha: CGFloat(a)/255)
    }

    // Alpha-composite `self` over `background`.
    func composited(over background: PixelColor, layerOpacity: Float = 1.0) -> PixelColor {
        let fgA = Float(a) / 255.0 * layerOpacity
        let bgA = Float(background.a) / 255.0
        let outA = fgA + bgA * (1 - fgA)
        guard outA > 0 else { return .clear }
        let out = { (fg: UInt8, bg: UInt8) -> UInt8 in
            UInt8((Float(fg) * fgA + Float(bg) * bgA * (1 - fgA)) / outA)
        }
        return PixelColor(r: out(r, background.r), g: out(g, background.g), b: out(b, background.b), a: UInt8(outA * 255))
    }
}
