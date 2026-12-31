import UIKit
import QuartzCore
import Metal
import CoreVideo

/// libmpv 离屏 FBO 渲染结果的显示层：
/// 渲染队列（专用串行队列，独占 OpenGL ES 3 上下文）把 mpv 画进 3 个轮转的离屏 FBO
/// （IOSurface 支持的 CVPixelBuffer，OpenGLES + Metal 兼容）；主线程在这里用 CVMetalTextureCache
/// 把同一块 IOSurface 零拷贝贴到 CAMetalLayer，并在 GPU 命令缓冲完成后回调释放 FBO 槽位。
/// 这样既不经过已废弃的 CAEAGLLayer 默认帧缓冲，也不会在后台执行任何 GL / Metal 命令。
final class MPVMetalVideoView: UIView {
    override class var layerClass: AnyClass { CAMetalLayer.self }

    private let device: MTLDevice?
    private let commandQueue: MTLCommandQueue?
    private var pipeline: MTLRenderPipelineState?
    private var sampler: MTLSamplerState?
    private var textureCache: CVMetalTextureCache?

    private struct Vertex {
        var x: Float
        var y: Float
        var u: Float
        var v: Float
    }

    /// 顶点：Metal NDC（y=+1 为屏幕顶部）；FLIP_Y=0 时 mpv 输出为「首行即图像顶部」，
    /// 因此屏幕顶部采样 v=0、底部采样 v=1。
    private static let shaderSource = """
    #include <metal_stdlib>
    using namespace metal;

    struct TVBoxVertexIn {
        float2 pos;
        float2 uv;
    };

    struct TVBoxVertexOut {
        float4 position [[position]];
        float2 uv;
    };

    vertex TVBoxVertexOut tvbox_vertex(const device TVBoxVertexIn *verts [[buffer(0)]], uint vid [[vertex_id]]) {
        TVBoxVertexOut out;
        out.position = float4(verts[vid].pos, 0.0, 1.0);
        out.uv = verts[vid].uv;
        return out;
    }

    fragment float4 tvbox_fragment(TVBoxVertexOut in [[stage_in]], texture2d<float> tex [[texture(0)]]) {
        constexpr sampler s(address::clamp_to_edge, filter::linear);
        return tex.sample(s, in.uv);
    }
    """

    override init(frame: CGRect) {
        let device = MTLCreateSystemDefaultDevice()
        self.device = device
        self.commandQueue = device?.makeCommandQueue()
        super.init(frame: frame)
        commonInit()
    }

    required init?(coder: NSCoder) {
        let device = MTLCreateSystemDefaultDevice()
        self.device = device
        self.commandQueue = device?.makeCommandQueue()
        super.init(coder: coder)
        commonInit()
    }

    private func commonInit() {
        backgroundColor = .black
        isOpaque = true
        isUserInteractionEnabled = false
        let layer = metalLayer
        layer.pixelFormat = .bgra8Unorm
        layer.framebufferOnly = true
        layer.isOpaque = true
        layer.backgroundColor = UIColor.black.cgColor
        guard let device else {
            Diag.log("mpv: metal device unavailable")
            return
        }
        do {
            let library = try device.makeLibrary(source: MPVMetalVideoView.shaderSource, options: nil)
            let desc = MTLRenderPipelineDescriptor()
            desc.vertexFunction = library.makeFunction(name: "tvbox_vertex")
            desc.fragmentFunction = library.makeFunction(name: "tvbox_fragment")
            desc.colorAttachments[0].pixelFormat = layer.pixelFormat
            pipeline = try device.makeRenderPipelineState(descriptor: desc)
            let samplerDesc = MTLSamplerDescriptor()
            samplerDesc.minFilter = .linear
            samplerDesc.magFilter = .linear
            samplerDesc.sAddressMode = .clampToEdge
            samplerDesc.tAddressMode = .clampToEdge
            sampler = device.makeSamplerState(descriptor: samplerDesc)
            var cache: CVMetalTextureCache?
            let status = CVMetalTextureCacheCreate(kCFAllocatorDefault, nil, device, nil, &cache)
            if status == kCVReturnSuccess, let cache {
                textureCache = cache
            }
            Diag.log("mpv: metal ready pipeline=\(pipeline != nil) cache=\(textureCache != nil)")
        } catch {
            Diag.log("mpv: metal pipeline failed: \(error.localizedDescription)")
        }
    }

    private var metalLayer: CAMetalLayer { layer as! CAMetalLayer }

    /// 当前可绘制像素尺寸（点 × 屏幕缩放）。
    var drawablePixelSize: CGSize {
        let bounds = self.bounds.size
        let scale = window?.screen.scale ?? UIScreen.main.scale
        return CGSize(width: max(1, bounds.width * scale), height: max(1, bounds.height * scale))
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        updateDrawableSize()
    }

    override func didMoveToWindow() {
        super.didMoveToWindow()
        updateDrawableSize()
    }

    func updateDrawableSize() {
        let scale = window?.screen.scale ?? UIScreen.main.scale
        let size = drawablePixelSize
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        metalLayer.contentsScale = scale
        if metalLayer.drawableSize != size {
            metalLayer.drawableSize = size
        }
        CATransaction.commit()
    }

    /// 主线程调用：把一帧 CVPixelBuffer 贴到 Metal 层。
    /// `scaleX` / `scaleY` 是视频在 drawable 中的占比（0…1），用于按视频宽高比居中留黑边（mpv 会把画面铺满 FBO）。
    /// 无论成功与否都会在 GPU 命令缓冲完成后（或立即失败时）调用 completion，用于释放 FBO 槽位。
    func display(pixelBuffer: CVPixelBuffer, scaleX: Float, scaleY: Float, completion: @escaping () -> Void) {
        guard let commandQueue, let pipeline, let sampler, let textureCache else {
            completion()
            return
        }
        let width = CVPixelBufferGetWidth(pixelBuffer)
        let height = CVPixelBufferGetHeight(pixelBuffer)
        guard width > 0, height > 0 else {
            completion()
            return
        }
        var cvTextureOut: CVMetalTexture?
        // 半浮点 FBO（RGBA16F，kCVPixelFormatType_64RGBAHalf）用于 10-bit / HDR 源，保持高精度不发生 dumb mode
        let bufferFormat = CVPixelBufferGetPixelFormatType(pixelBuffer)
        let metalFormat: MTLPixelFormat = bufferFormat == kCVPixelFormatType_64RGBAHalf ? .rgba16Float : .bgra8Unorm
        let texStatus = CVMetalTextureCacheCreateTextureFromImage(
            kCFAllocatorDefault, textureCache, pixelBuffer, nil, metalFormat, width, height, 0, &cvTextureOut
        )
        guard texStatus == kCVReturnSuccess,
              let cvTexture = cvTextureOut,
              let sourceTexture = CVMetalTextureGetTexture(cvTexture) else {
            completion()
            return
        }
        CVMetalTextureCacheFlush(textureCache, 0)
        guard let drawable = metalLayer.nextDrawable() else {
            completion()
            return
        }
        let pass = MTLRenderPassDescriptor()
        pass.colorAttachments[0].texture = drawable.texture
        pass.colorAttachments[0].loadAction = .clear
        pass.colorAttachments[0].storeAction = .store
        pass.colorAttachments[0].clearColor = MTLClearColorMake(0, 0, 0, 1)
        guard let commandBuffer = commandQueue.makeCommandBuffer(),
              let encoder = commandBuffer.makeRenderCommandEncoder(descriptor: pass) else {
            completion()
            return
        }
        let sx = max(0.01, min(1, scaleX))
        let sy = max(0.01, min(1, scaleY))
        var vertices: [Vertex] = [
            Vertex(x: -sx, y: -sy, u: 0, v: 1),
            Vertex(x: sx, y: -sy, u: 1, v: 1),
            Vertex(x: -sx, y: sy, u: 0, v: 0),
            Vertex(x: sx, y: sy, u: 1, v: 0),
        ]
        encoder.setRenderPipelineState(pipeline)
        encoder.setVertexBytes(&vertices, length: MemoryLayout<Vertex>.stride * vertices.count, index: 0)
        encoder.setFragmentTexture(sourceTexture, index: 0)
        encoder.setFragmentSamplerState(sampler, index: 0)
        encoder.drawPrimitives(type: .triangleStrip, vertexStart: 0, vertexCount: 4)
        encoder.endEncoding()
        commandBuffer.present(drawable)
        let heldTexture = cvTexture
        commandBuffer.addCompletedHandler { _ in
            // 持有 cvTexture 直到 GPU 完成，避免纹理在 Metal 采样期间被释放
            _ = heldTexture
            completion()
        }
        commandBuffer.commit()
    }
}
