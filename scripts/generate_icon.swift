// Generates Dewdrop's app icon as a .iconset of PNGs.
// Usage: swift scripts/generate_icon.swift <output.iconset-dir>
//
// A glossy water droplet on a blue gradient squircle: diagonal background
// gradient with a soft top-left glow, a hand-built teardrop filled with a
// glass-like vertical gradient, a specular highlight, a soft cast shadow, and a
// thin light rim. Minimal but dimensional.

import AppKit

let args = CommandLine.arguments
guard args.count == 2 else {
    FileHandle.standardError.write(Data("usage: generate_icon.swift <iconset-dir>\n".utf8))
    exit(2)
}
let outDir = args[1]
try? FileManager.default.createDirectory(atPath: outDir, withIntermediateDirectories: true)

func rgb(_ r: CGFloat, _ g: CGFloat, _ b: CGFloat, _ a: CGFloat = 1) -> NSColor {
    NSColor(calibratedRed: r, green: g, blue: b, alpha: a)
}

/// A teardrop path inside `box`: pointed at top, round bulb at the bottom.
func teardrop(in box: NSRect) -> NSBezierPath {
    let cx = box.midX
    let r = box.width * 0.40
    let byc = box.minY + r            // bulb center
    let tip = NSPoint(x: cx, y: box.maxY)
    let h = box.maxY - byc            // height of the pointed section
    let left = NSPoint(x: cx - r, y: byc)

    let p = NSBezierPath()
    p.move(to: tip)
    p.curve(to: left,
            controlPoint1: NSPoint(x: cx - r * 0.16, y: byc + h * 0.55),
            controlPoint2: NSPoint(x: cx - r * 1.02, y: byc + h * 0.30))
    // Bottom bulb: left (180°) through bottom (270°) to right (360°).
    p.appendArc(withCenter: NSPoint(x: cx, y: byc), radius: r,
                startAngle: 180, endAngle: 360, clockwise: false)
    p.curve(to: tip,
            controlPoint1: NSPoint(x: cx + r * 1.02, y: byc + h * 0.30),
            controlPoint2: NSPoint(x: cx + r * 0.16, y: byc + h * 0.55))
    p.close()
    return p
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

    // --- Background squircle -------------------------------------------------
    let inset = size * 0.075
    let bgRect = NSRect(x: inset, y: inset, width: size - 2 * inset, height: size - 2 * inset)
    let radius = bgRect.width * 0.2237
    let bg = NSBezierPath(roundedRect: bgRect, xRadius: radius, yRadius: radius)

    let bgGradient = NSGradient(colors: [
        rgb(0.02, 0.30, 0.86),   // deep blue (bottom)
        rgb(0.10, 0.55, 0.98),   // mid
        rgb(0.30, 0.80, 1.00),   // bright cyan (top)
    ], atLocations: [0.0, 0.55, 1.0], colorSpace: .deviceRGB)!
    bgGradient.draw(in: bg, angle: 62)

    // Soft top-left glow for depth.
    NSGraphicsContext.saveGraphicsState()
    bg.addClip()
    let glow = NSGradient(colors: [rgb(1, 1, 1, 0.35), rgb(1, 1, 1, 0)])!
    let glowRect = NSRect(x: bgRect.minX, y: bgRect.midY, width: bgRect.width, height: bgRect.height * 0.7)
    glow.draw(in: NSBezierPath(ovalIn: glowRect), relativeCenterPosition: NSPoint(x: -0.35, y: 0.35))
    NSGraphicsContext.restoreGraphicsState()

    // --- Droplet -------------------------------------------------------------
    let dropW = size * 0.44
    let dropH = size * 0.56
    let box = NSRect(x: (size - dropW) / 2, y: (size - dropH) / 2 * 0.92, width: dropW, height: dropH)
    let drop = teardrop(in: box)

    // Soft cast shadow.
    NSGraphicsContext.saveGraphicsState()
    let shadow = NSShadow()
    shadow.shadowColor = rgb(0.0, 0.12, 0.35, 0.45)
    shadow.shadowBlurRadius = size * 0.035
    shadow.shadowOffset = NSSize(width: 0, height: -size * 0.016)
    shadow.set()
    rgb(0.85, 0.93, 1.0).setFill()
    drop.fill()
    NSGraphicsContext.restoreGraphicsState()

    // Glassy gradient fill + specular highlight, clipped to the droplet.
    NSGraphicsContext.saveGraphicsState()
    drop.addClip()
    let dropGradient = NSGradient(colors: [
        rgb(0.62, 0.84, 1.00),   // soft blue (bottom)
        rgb(0.90, 0.97, 1.00),   // near white (upper)
        rgb(1.00, 1.00, 1.00),   // white (tip)
    ], atLocations: [0.0, 0.72, 1.0], colorSpace: .deviceRGB)!
    dropGradient.draw(in: box, angle: 90)

    let highlight = NSGradient(colors: [rgb(1, 1, 1, 0.9), rgb(1, 1, 1, 0)])!
    let hlRect = NSRect(x: box.minX + box.width * 0.22,
                        y: box.minY + box.height * 0.42,
                        width: box.width * 0.42,
                        height: box.height * 0.34)
    highlight.draw(in: NSBezierPath(ovalIn: hlRect), relativeCenterPosition: NSPoint(x: 0, y: 0.1))
    NSGraphicsContext.restoreGraphicsState()

    // Thin light rim.
    drop.lineWidth = size * 0.006
    rgb(1, 1, 1, 0.55).setStroke()
    drop.stroke()

    NSGraphicsContext.restoreGraphicsState()
    return rep.representation(using: .png, properties: [:])!
}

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
