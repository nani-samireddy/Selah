// Offline artwork renderer. Requires macOS Metal only when regenerating the bundled MP4s.
import Foundation
import Metal

struct Settings {
    var width: UInt32; var height: UInt32; var family: UInt32; var level: UInt32
    var time: Float; var duration: Float
}
func fail(_ message: String) -> Never {
    FileHandle.standardError.write(Data((message + "\n").utf8)); exit(1)
}
let args = CommandLine.arguments
if args.count != 10 { fail("Usage: render shader family level width height duration fps startFrame frameCount") }
guard let family = UInt32(args[2]), let level = UInt32(args[3]),
      let width = UInt32(args[4]), let height = UInt32(args[5]),
      let duration = Float(args[6]), let fps = Float(args[7]),
      let first = Int(args[8]), let count = Int(args[9]),
      family < 4, (1...3).contains(level), width > 0, height > 0, fps > 0, duration > 0,
      let device = MTLCreateSystemDefaultDevice(), let queue = device.makeCommandQueue()
else { fail("Invalid renderer settings or Metal unavailable") }
let source: String
do { source = try String(contentsOfFile: args[1], encoding: .utf8) } catch { fail("Could not read shader: \(error)") }
let pipeline: MTLComputePipelineState
do {
    let library = try device.makeLibrary(source: source, options: nil)
    guard let function = library.makeFunction(name: "render") else { fail("Missing render kernel") }
    pipeline = try device.makeComputePipelineState(function: function)
} catch { fail("Metal compilation failed: \(error)") }
let descriptor = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .rgba8Uint, width: Int(width), height: Int(height), mipmapped: false)
descriptor.usage = [.shaderWrite]; descriptor.storageMode = .shared
guard let texture = device.makeTexture(descriptor: descriptor) else { fail("Could not allocate frame") }
let rowBytes = Int(width) * 4
var pixels = [UInt8](repeating: 0, count: rowBytes * Int(height))
for frame in first..<(first + count) {
    autoreleasepool {
        var settings = Settings(width: width, height: height, family: family, level: level, time: Float(frame) / fps, duration: duration)
        guard let command = queue.makeCommandBuffer(), let encoder = command.makeComputeCommandEncoder() else { fail("Could not create render command") }
        encoder.setComputePipelineState(pipeline)
        encoder.setTexture(texture, index: 0)
        encoder.setBytes(&settings, length: MemoryLayout<Settings>.stride, index: 0)
        encoder.dispatchThreads(MTLSize(width: Int(width), height: Int(height), depth: 1), threadsPerThreadgroup: MTLSize(width: 16, height: 16, depth: 1))
        encoder.endEncoding(); command.commit(); command.waitUntilCompleted()
        if let error = command.error { fail("Render failed: \(error)") }
        texture.getBytes(&pixels, bytesPerRow: rowBytes, from: MTLRegionMake2D(0, 0, Int(width), Int(height)), mipmapLevel: 0)
        FileHandle.standardOutput.write(Data(pixels))
    }
}
