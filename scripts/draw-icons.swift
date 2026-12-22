import AppKit

// Draws the app icon into Artwork/ and Resources/, plus a menu bar icon preview.
// Run through scripts/make-icons.sh.

func color(_ hex: UInt32, _ alpha: CGFloat = 1) -> NSColor {
    NSColor(srgbRed: CGFloat((hex >> 16) & 0xff) / 255, green: CGFloat((hex >> 8) & 0xff) / 255,
            blue: CGFloat(hex & 0xff) / 255, alpha: alpha)
}

func rounded(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ r: CGFloat) -> NSBezierPath {
    NSBezierPath(roundedRect: NSRect(x: x, y: y, width: w, height: h), xRadius: r, yRadius: r)
}

func fill(_ path: NSBezierPath, _ colors: [NSColor], angle: CGFloat = 90) {
    NSGradient(colors: colors)!.draw(in: path, angle: angle)
}

func shadowed(_ tint: NSColor, blur: CGFloat, drop: CGFloat, scale: CGFloat, _ body: () -> Void) {
    NSGraphicsContext.saveGraphicsState()
    let shadow = NSShadow()
    // Shadow metrics are in device space, so they are scaled by hand.
    shadow.shadowColor = tint
    shadow.shadowBlurRadius = blur * scale
    shadow.shadowOffset = NSSize(width: 0, height: -drop * scale)
    shadow.set()
    body()
    NSGraphicsContext.restoreGraphicsState()
}

/// 1024×1024 design space, top-left origin (so a 90° gradient runs top to bottom).
/// Up to 32px the display is drawn larger and flatter so that it survives the pixel grid.
func drawAppIcon(scale: CGFloat) {
    let small = scale * 1024 <= 32
    let tiny = scale * 1024 <= 16
    let silver = [color(0xf6f7f9), color(0xc3c7ce), color(0x8d929b)]

    // Silver body, showing as the lip under the tile.
    let body = rounded(76, 92, 872, 846, 200)
    shadowed(color(0x000000, 0.35), blur: 30, drop: 14, scale: scale) {
        color(0xb9bdc4).setFill()
        body.fill()
    }
    fill(body, [color(0xe9ebef), color(0xe9ebef), color(0xd9dce1), color(0x80858e)])

    // Status light on the lip: it stays lit.
    shadowed(color(0xffb21f, 0.95), blur: 26, drop: 0, scale: scale) {
        color(0xffc43d).setFill()
        rounded(462, 882, 100, 22, 11).fill()
    }

    // Glossy warm tile.
    let tile = rounded(76, 92, 872, 764, 196)
    fill(tile, [color(0xffb52e), color(0xf2790a), color(0xc94a00)])
    NSGraphicsContext.saveGraphicsState()
    tile.addClip()
    let gloss = NSBezierPath()
    gloss.move(to: NSPoint(x: 76, y: 92))
    gloss.line(to: NSPoint(x: 948, y: 92))
    gloss.line(to: NSPoint(x: 948, y: 290))
    gloss.curve(to: NSPoint(x: 76, y: 470),
                controlPoint1: NSPoint(x: 660, y: 300), controlPoint2: NSPoint(x: 300, y: 350))
    gloss.close()
    fill(gloss, [color(0xffffff, 0.30), color(0xffffff, 0.04)])
    NSGraphicsContext.restoreGraphicsState()
    color(0xffe0a3, 0.75).setStroke()
    let rim = rounded(80, 96, 864, 756, 192)
    rim.lineWidth = 7
    rim.stroke()

    if small {
        color(0xffffff).setFill()
        rounded(144, 184, 736, 512, 72).fill()
        rounded(448, 690, 128, 70, 0).fill()
        rounded(304, 744, 416, 68, 20).fill()
        drawSun(center: NSPoint(x: 512, y: 440), disc: tiny ? 144 : 96,
                rays: tiny ? nil : (inner: 150, outer: 196, width: 60))
        return
    }

    // Silver display.
    let stand = NSBezierPath()
    stand.move(to: NSPoint(x: 462, y: 620))
    stand.line(to: NSPoint(x: 562, y: 620))
    stand.line(to: NSPoint(x: 584, y: 726))
    stand.line(to: NSPoint(x: 440, y: 726))
    stand.close()
    let foot = rounded(350, 710, 324, 46, 23)
    let frame = rounded(184, 228, 656, 440, 62)
    shadowed(color(0x5a1d00, 0.45), blur: 36, drop: 20, scale: scale) {
        color(0xd5d8de).setFill()
        stand.fill()
        foot.fill()
        frame.fill()
    }
    fill(stand, [color(0x9ba0a9), color(0xd5d8de)])
    fill(foot, silver)
    fill(frame, silver)

    // Lit screen.
    let screen = rounded(222, 266, 580, 364, 34)
    NSGraphicsContext.saveGraphicsState()
    screen.addClip()
    NSGradient(colors: [color(0xffffff), color(0xfff1b8), color(0xffcf4d)])!
        .draw(fromCenter: NSPoint(x: 512, y: 448), radius: 0,
              toCenter: NSPoint(x: 512, y: 448), radius: 340,
              options: [.drawsAfterEndingLocation])
    NSGraphicsContext.restoreGraphicsState()

    drawSun(center: NSPoint(x: 512, y: 448), disc: 72, rays: (inner: 108, outer: 144, width: 34))
}

func drawSun(center: NSPoint, disc: CGFloat, rays: (inner: CGFloat, outer: CGFloat, width: CGFloat)?) {
    color(0xe86400).set()
    NSBezierPath(ovalIn: NSRect(x: center.x - disc, y: center.y - disc,
                                width: disc * 2, height: disc * 2)).fill()
    guard let rays else { return }
    let path = NSBezierPath()
    for step in 0..<8 {
        let angle = CGFloat(step) * .pi / 4
        path.move(to: NSPoint(x: center.x + cos(angle) * rays.inner, y: center.y + sin(angle) * rays.inner))
        path.line(to: NSPoint(x: center.x + cos(angle) * rays.outer, y: center.y + sin(angle) * rays.outer))
    }
    path.lineWidth = rays.width
    path.lineCapStyle = .round
    path.stroke()
}

func png(width: Int, height: Int, to path: String, _ draw: () -> Void) {
    let rep = NSBitmapImageRep(
        bitmapDataPlanes: nil, pixelsWide: width, pixelsHigh: height, bitsPerSample: 8,
        samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB,
        bytesPerRow: 0, bitsPerPixel: 0)!
    let context = NSGraphicsContext(bitmapImageRep: rep)!.cgContext
    context.translateBy(x: 0, y: CGFloat(height))
    context.scaleBy(x: 1, y: -1)
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(cgContext: context, flipped: true)
    draw()
    NSGraphicsContext.restoreGraphicsState()
    try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: path))
}

func appIcon(_ pixels: Int, to path: String) {
    let scale = CGFloat(pixels) / 1024
    png(width: pixels, height: pixels, to: path) {
        NSGraphicsContext.current!.cgContext.scaleBy(x: scale, y: scale)
        drawAppIcon(scale: scale)
    }
}

/// Off and on, on light and dark bars, at 1x (top) and 2x (bottom), tinted as templates are.
func menuBarPreview(to path: String) {
    png(width: 144, height: 72, to: path) {
        let context = NSGraphicsContext.current!.cgContext
        for (column, (dark, isOn)) in [(false, false), (false, true), (true, false), (true, true)].enumerated() {
            let x = CGFloat(column) * 36
            (dark ? color(0x262628) : color(0xececee)).setFill()
            NSRect(x: x, y: 0, width: 36, height: 72).fill()
            for (scale, origin) in [(CGFloat(1), NSPoint(x: x + 9, y: 9)), (2, NSPoint(x: x, y: 36))] {
                context.saveGState()
                context.translateBy(x: origin.x, y: origin.y)
                context.beginTransparencyLayer(auxiliaryInfo: nil)
                context.scaleBy(x: scale, y: scale)
                StatusIcon.draw(isOn: isOn)
                context.setBlendMode(.sourceIn)
                context.setFillColor((dark ? NSColor.white : NSColor.black).cgColor)
                context.fill(CGRect(x: 0, y: 0, width: 18, height: 18))
                context.endTransparencyLayer()
                context.restoreGState()
            }
        }
    }
}

@main
enum DrawIcons {
    static func main() {
        let work = CommandLine.arguments[1]
        let iconset = work + "/StayLit.iconset"
        try! FileManager.default.createDirectory(atPath: iconset, withIntermediateDirectories: true)
        appIcon(1024, to: "Artwork/StayLit.png")
        for size in [16, 32, 128, 256, 512] {
            appIcon(size, to: "\(iconset)/icon_\(size)x\(size).png")
            appIcon(size * 2, to: "\(iconset)/icon_\(size)x\(size)@2x.png")
        }
        menuBarPreview(to: work + "/menubar.png")
    }
}
