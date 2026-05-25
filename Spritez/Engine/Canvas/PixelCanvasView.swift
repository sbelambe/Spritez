import UIKit
import Metal
import SwiftUI

// MARK: - Uniforms (must match CanvasShaders.metal layout exactly)

struct CanvasUniforms {
    var viewportSize: SIMD2<Float>
    var canvasSize: SIMD2<Float>
    var pan: SIMD2<Float>
    var zoom: Float
    var gridOpacity: Float
    var showGrid: UInt32
    var _pad: UInt32 = 0
}

// MARK: - UIView subclass with CAMetalLayer

final class PixelCanvasUIView: UIView {

    // MARK: Metal objects
    private var metalLayer: CAMetalLayer!
    private var device: MTLDevice!
    private var commandQueue: MTLCommandQueue!
    private var pipelineState: MTLRenderPipelineState!
    private var canvasTexture: MTLTexture?
    private var lastTextureSize: (Int, Int) = (0, 0)

    // MARK: State
    var canvasState: CanvasState? {
        didSet { recenterIfNeeded(); setNeedsRender() }
    }
    /// Called after every committed stroke so the parent view can update previews.
    var onStrokeCommitted: (() -> Void)?

    private let engine = DrawingEngine()
    private var activeTouchCount = 0
    private var pinchAnchor: CGPoint = .zero
    private var panStart: SIMD2<Float> = .zero

    // MARK: Layer class
    override class var layerClass: AnyClass { CAMetalLayer.self }

    // MARK: Init
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupMetal()
        setupGestures()
        setupPencilInteraction()
        isMultipleTouchEnabled = true
    }
    required init?(coder: NSCoder) { fatalError("init(coder:) not used") }

    // MARK: Layout
    override func layoutSubviews() {
        super.layoutSubviews()
        let scale = window?.screen.nativeScale ?? 2.0
        metalLayer.drawableSize = CGSize(width: bounds.width * scale, height: bounds.height * scale)
        recenterIfNeeded()
        setNeedsRender()
    }

    // MARK: - Metal setup
    private func setupMetal() {
        guard let dev = MTLCreateSystemDefaultDevice() else { fatalError("Metal not available") }
        device = dev
        commandQueue = device.makeCommandQueue()!
        metalLayer = layer as! CAMetalLayer
        metalLayer.device = device
        metalLayer.pixelFormat = .bgra8Unorm
        metalLayer.framebufferOnly = true

        let library = device.makeDefaultLibrary()!
        let desc = MTLRenderPipelineDescriptor()
        desc.vertexFunction   = library.makeFunction(name: "canvas_vertex")
        desc.fragmentFunction = library.makeFunction(name: "canvas_fragment")
        desc.colorAttachments[0].pixelFormat = .bgra8Unorm
        pipelineState = try! device.makeRenderPipelineState(descriptor: desc)
    }

    // MARK: - Gestures
    private func setupGestures() {
        let pinch = UIPinchGestureRecognizer(target: self, action: #selector(handlePinch))
        addGestureRecognizer(pinch)

        let pan2 = UIPanGestureRecognizer(target: self, action: #selector(handleTwoFingerPan))
        pan2.minimumNumberOfTouches = 2
        pan2.maximumNumberOfTouches = 2
        addGestureRecognizer(pan2)

        // Phase 3: pencil hover
        let hover = UIHoverGestureRecognizer(target: self, action: #selector(handleHover))
        addGestureRecognizer(hover)
    }

    // Phase 3: Apple Pencil double-tap (toggle pencil ↔ eraser)
    private func setupPencilInteraction() {
        let pencilInteraction = UIPencilInteraction()
        pencilInteraction.delegate = self
        addInteraction(pencilInteraction)
    }

    @objc private func handlePinch(_ g: UIPinchGestureRecognizer) {
        guard let state = canvasState else { return }
        if g.state == .began { pinchAnchor = g.location(in: self) }
        if g.state == .changed {
            state.applyZoom(Float(g.scale), around: pinchAnchor)
            g.scale = 1
            setNeedsRender()
        }
    }

    @objc private func handleTwoFingerPan(_ g: UIPanGestureRecognizer) {
        guard let state = canvasState else { return }
        if g.state == .began { panStart = SIMD2(state.panX, state.panY) }
        if g.state == .changed {
            let t = g.translation(in: self)
            state.panX = panStart.x + Float(t.x)
            state.panY = panStart.y + Float(t.y)
            setNeedsRender()
        }
    }

    @objc private func handleHover(_ g: UIHoverGestureRecognizer) {
        guard let state = canvasState else { return }
        switch g.state {
        case .began, .changed:
            state.hoverPixel = state.canvasPoint(from: g.location(in: self))
            setNeedsRender()
        default:
            state.hoverPixel = nil
            setNeedsRender()
        }
    }

    // MARK: - Touch handling (drawing)

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let state = canvasState else { return }
        activeTouchCount += touches.count
        guard activeTouchCount == 1, let touch = touches.first else { return }
        state.hoverPixel = nil
        updatePressure(from: touch, state: state)
        engine.touchBegan(at: touch.location(in: self), state: state)
        setNeedsRender()
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let state = canvasState, activeTouchCount == 1,
              let touch = touches.first else { return }
        updatePressure(from: touch, state: state)
        // Process coalesced touches for smoother pencil lines.
        let allTouches = event?.coalescedTouches(for: touch) ?? [touch]
        for t in allTouches {
            engine.touchMoved(to: t.location(in: self), state: state)
        }
        setNeedsRender()
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let state = canvasState else { return }
        activeTouchCount = max(0, activeTouchCount - touches.count)
        if activeTouchCount == 0 {
            state.currentPressure = 1.0
            engine.touchEnded(state: state)
            onStrokeCommitted?()
            setNeedsRender()
        }
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        touchesEnded(touches, with: event)
    }

    private func updatePressure(from touch: UITouch, state: CanvasState) {
        guard touch.type == .pencil, state.pencilPressureEnabled else {
            state.currentPressure = 1.0
            return
        }
        let max = touch.maximumPossibleForce
        state.currentPressure = max > 0 ? Float(touch.force / max) : 1.0
    }

    // MARK: - Render

    private var renderScheduled = false

    func setNeedsRender() {
        guard !renderScheduled else { return }
        renderScheduled = true
        DispatchQueue.main.async { [weak self] in
            self?.renderScheduled = false
            self?.render()
        }
    }

    private func recenterIfNeeded() {
        guard let state = canvasState, bounds.width > 0,
              state.panX == 0, state.panY == 0 else { return }
        state.centerCanvas(viewportSize: bounds.size)
    }

    private func render() {
        guard let drawable = metalLayer.nextDrawable(), let state = canvasState else { return }
        let scale = window?.screen.nativeScale ?? 2.0
        let w = state.canvasWidth, h = state.canvasHeight

        // Recreate texture only when canvas size changes.
        if canvasTexture == nil || lastTextureSize != (w, h) {
            let desc = MTLTextureDescriptor.texture2DDescriptor(
                pixelFormat: .rgba8Unorm, width: w, height: h, mipmapped: false)
            desc.usage       = .shaderRead
            desc.storageMode = .shared
            canvasTexture    = device.makeTexture(descriptor: desc)
            lastTextureSize  = (w, h)
        }

        // Choose composite mode.
        var pixels: [UInt8]
        if state.showOnionSkin {
            pixels = LayerCompositor.compositeWithOnionSkin(
                frame: state.activeFrame, prev: state.previousFrame, next: state.nextFrame,
                width: w, height: h, opacity: state.onionSkinOpacity)
        } else {
            pixels = LayerCompositor.composite(frame: state.activeFrame, width: w, height: h)
        }

        // Overlay pencil hover cursor.
        LayerCompositor.applyHoverCursor(state.hoverPixel, to: &pixels, width: w, height: h)

        canvasTexture?.replace(
            region: MTLRegionMake2D(0, 0, w, h),
            mipmapLevel: 0, withBytes: pixels, bytesPerRow: w * 4)

        var uniforms = CanvasUniforms(
            viewportSize: SIMD2(Float(bounds.width * scale), Float(bounds.height * scale)),
            canvasSize:   SIMD2(Float(w), Float(h)),
            pan:          SIMD2(state.panX * Float(scale), state.panY * Float(scale)),
            zoom:         state.zoom * Float(scale),
            gridOpacity:  0.5,
            showGrid:     state.showGrid ? 1 : 0
        )

        let passDesc = MTLRenderPassDescriptor()
        passDesc.colorAttachments[0].texture     = drawable.texture
        passDesc.colorAttachments[0].loadAction  = .clear
        passDesc.colorAttachments[0].clearColor  = MTLClearColor(red: 0.18, green: 0.18, blue: 0.18, alpha: 1)
        passDesc.colorAttachments[0].storeAction = .store

        let cmd     = commandQueue.makeCommandBuffer()!
        let encoder = cmd.makeRenderCommandEncoder(descriptor: passDesc)!
        encoder.setRenderPipelineState(pipelineState)
        if let tex = canvasTexture { encoder.setFragmentTexture(tex, index: 0) }
        encoder.setFragmentBytes(&uniforms, length: MemoryLayout<CanvasUniforms>.stride, index: 0)
        encoder.drawPrimitives(type: .triangleStrip, vertexStart: 0, vertexCount: 4)
        encoder.endEncoding()
        cmd.present(drawable)
        cmd.commit()
    }
}

// MARK: - Apple Pencil double-tap (Phase 3)

extension PixelCanvasUIView: UIPencilInteractionDelegate {
    func pencilInteractionDidTap(_ interaction: UIPencilInteraction) {
        guard let state = canvasState else { return }
        switch UIPencilInteraction.preferredTapAction {
        case .switchEraser:
            state.activeTool = (state.activeTool == .eraser) ? .pencil : .eraser
        case .switchPrevious:
            state.activeTool = (state.activeTool == .eraser) ? .pencil : .eraser
        default:
            state.activeTool = (state.activeTool == .eraser) ? .pencil : .eraser
        }
    }
}

// MARK: - SwiftUI wrapper

struct PixelCanvasView: UIViewRepresentable {
    var canvasState: CanvasState
    var onStrokeCommitted: (() -> Void)? = nil

    func makeUIView(context: Context) -> PixelCanvasUIView {
        let view = PixelCanvasUIView()
        view.canvasState       = canvasState
        view.onStrokeCommitted = onStrokeCommitted
        return view
    }

    func updateUIView(_ uiView: PixelCanvasUIView, context: Context) {
        uiView.canvasState       = canvasState
        uiView.onStrokeCommitted = onStrokeCommitted
        uiView.setNeedsRender()
    }
}
