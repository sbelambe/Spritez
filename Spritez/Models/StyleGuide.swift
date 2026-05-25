import Foundation

struct StyleGuide: Codable, Equatable {
    var genre: GameGenre
    var resolution: SpriteResolution
    var colorLimit: Int
    var outlineStyle: OutlineStyle
    var shadingStyle: ShadingStyle
    var proportionStyle: ProportionStyle
    var lightDirection: LightDirection
    var animationLevel: AnimationLevel

    static let `default` = StyleGuide(
        genre: .platformer,
        resolution: .r16,
        colorLimit: 16,
        outlineStyle: .black,
        shadingStyle: .cel2,
        proportionStyle: .standard,
        lightDirection: .topLeft,
        animationLevel: .basic
    )
}
