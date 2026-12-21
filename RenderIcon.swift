import AppKit

let artwork = NSImage(contentsOfFile: "AppIcon.svg")!
for size in [16, 32, 128, 256, 512] {
    for scale in [1, 2] {
        let width = size * scale
        let image = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: width, pixelsHigh: width,
                                     bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true,
                                     isPlanar: false, colorSpaceName: .deviceRGB,
                                     bytesPerRow: 0, bitsPerPixel: 0)!
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: image)
        artwork.draw(in: NSRect(x: 0, y: 0, width: width, height: width))
        NSGraphicsContext.restoreGraphicsState()
        let suffix = scale == 2 ? "@2x" : ""
        let file = ".build/AppIcon.iconset/icon_\(size)x\(size)\(suffix).png"
        try image.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: file))
    }
}
