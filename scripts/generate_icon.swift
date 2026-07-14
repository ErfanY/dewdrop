// Generates Dewdrop's app icon as a .iconset of PNGs.
// Usage: swift scripts/generate_icon.swift <output.iconset-dir>
// A minimal droplet glyph on a blue gradient squircle.

import AppKit

let args = CommandLine.arguments
guard args.count == 2 else {
    FileHandle.standardError.write(Data("usage: generate_icon.swift <iconset-dir>\n".utf8))
    exit(2)
}
let outDir = args[1]
try? FileManager.default.createDirectory(atPath: outDir, withIntermediateDirectories: true)

// White-tinted droplet image at a given point size.
func whiteDroplet(pointSize: CGFloat) -> NSImage? {
    let config = NSImage.SymbolConfiguration(pointSize: pointSize, weight: .regular)
    guard let base = NSImage(systemSymbolName: "drop.fill", accessibilityDescription: nil)?
        .withSymbolConfiguration(config) else { return nil }
    let size = base.size
    let img = NSImage(size: size)
    img.lockFocus()
    base.draw(in: NSRect(origin: .zero, size: size))
    NSColor.white.set()
    NSRect(origin: .zero, size: size).fill(using: .sourceAtop)
    img.unlockFocus()
    return img
}

func makeIconPNG(pixels: Int) -> Data {
    let rep = NSBitmapImageRep(
        bitmapDataPlanes: nil, pixelsWide: pixels, pixelsHigh: pixels,
        bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
        colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0
    )!
    let ctx = NSGraphicsContext(bitmapImageRep: rep)!
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = ctx

    let size = CGFloat(pixels)
    let inset = size * 0.085
    let rect = NSRect(x: inset, y: inset, width: size - 2 * inset, height: size - 2 * inset)
    let radius = rect.width * 0.2237 // macOS squircle-ish
    let path = NSBezierPath(roundedRect: rect, xRadius: radius, yRadius: radius)

    let bottom = NSColor(calibratedRed: 0.04, green: 0.52, blue: 1.0, alpha: 1.0)
    let top = NSColor(calibratedRed: 0.36, green: 0.80, blue: 0.99, alpha: 1.0)
    let gradient = NSGradient(starting: bottom, ending: top)!
    gradient.draw(in: path, angle: 90)

    if let droplet = whiteDroplet(pointSize: size * 0.52) {
        let d = droplet.size
        let scale = min((size * 0.52) / d.width, (size * 0.52) / d.height)
        let w = d.width * scale, h = d.height * scale
        let dr = NSRect(x: (size - w) / 2, y: (size - h) / 2, width: w, height: h)
        droplet.draw(in: dr, from: .zero, operation: .sourceOver, fraction: 0.96)
    }

    NSGraphicsContext.restoreGraphicsState()
    return rep.representation(using: .png, properties: [:])!
}

// (filename, pixel size) pairs for a standard macOS iconset.
let entries: [(String, Int)] = [
    ("icon_16x16.png", 16), ("icon_16x16@2x.png", 32),
    ("icon_32x32.png", 32), ("icon_32x32@2x.png", 64),
    ("icon_128x128.png", 128), ("icon_128x128@2x.png", 256),
    ("icon_256x256.png", 256), ("icon_256x256@2x.png", 512),
    ("icon_512x512.png", 512), ("icon_512x512@2x.png", 1024),
]

for (name, px) in entries {
    let data = makeIconPNG(pixels: px)
    let url = URL(fileURLWithPath: outDir).appendingPathComponent(name)
    try? data.write(to: url)
}
print("Wrote \(entries.count) PNGs to \(outDir)")
