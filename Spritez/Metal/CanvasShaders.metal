#include <metal_stdlib>
using namespace metal;

struct CanvasUniforms {
    float2 viewportSize;   // physical pixels
    float2 canvasSize;     // canvas width/height in pixels
    float2 pan;            // canvas origin in physical pixels
    float  zoom;           // physical pixels per canvas pixel
    float  gridOpacity;
    uint   showGrid;
    uint   _pad;
};

struct VertexOut {
    float4 position [[position]];
};

// Full-screen triangle strip (4 vertices covering the viewport).
vertex VertexOut canvas_vertex(uint vertexID [[vertex_id]]) {
    constexpr float2 positions[4] = {
        {-1.0, -1.0}, {1.0, -1.0}, {-1.0, 1.0}, {1.0, 1.0}
    };
    VertexOut out;
    out.position = float4(positions[vertexID], 0.0, 1.0);
    return out;
}

fragment float4 canvas_fragment(VertexOut         in  [[stage_in]],
                                texture2d<float>  tex [[texture(0)]],
                                constant CanvasUniforms &u [[buffer(0)]]) {
    // in.position.xy is in physical pixels (top-left origin, y down).
    float2 screenPos = in.position.xy;

    // Map to canvas-pixel coordinates (fractional).
    float2 canvasCoord = (screenPos - u.pan) / u.zoom;

    // Background checkerboard (8×8 physical-pixel tiles).
    int2   tile    = int2(floor(screenPos / 8.0));
    bool   checker = ((tile.x + tile.y) & 1) == 0;
    float3 bgColor = checker ? float3(0.82) : float3(0.65);

    // Out-of-canvas area — just the background.
    if (canvasCoord.x < 0.0 || canvasCoord.x >= u.canvasSize.x ||
        canvasCoord.y < 0.0 || canvasCoord.y >= u.canvasSize.y) {
        return float4(bgColor, 1.0);
    }

    // Sample canvas texture with nearest-neighbour (pixel art).
    constexpr sampler s(filter::nearest, address::clamp_to_edge);
    float2  texCoord = (floor(canvasCoord) + 0.5) / u.canvasSize;
    float4  pixel    = tex.sample(s, texCoord);

    // Composite pixel over checkerboard background.
    float3  rgb = mix(bgColor, pixel.rgb, pixel.a);
    float4  out = float4(rgb, 1.0);

    // Grid overlay: show when zoom ≥ 4.
    if (u.showGrid != 0 && u.zoom >= 4.0) {
        float2 frac  = fract(canvasCoord);
        float  thick = 1.0 / u.zoom;          // 1 physical pixel
        if (frac.x < thick || frac.y < thick) {
            float3 gridColor = float3(0.5);
            out = float4(mix(out.rgb, gridColor, u.gridOpacity * 0.6), 1.0);
        }
    }

    return out;
}
