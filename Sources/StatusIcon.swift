import AppKit

/// Menu bar template icon: a lit display with a sun when on, an empty outlined display when off.
enum StatusIcon {
    static func image(isOn: Bool) -> NSImage {
        let image = NSImage(size: NSSize(width: 18, height: 18), flipped: true) { _ in
            draw(isOn: isOn)
            return true
        }
        image.isTemplate = true
        return image
    }

    /// Draws in an 18×18 point, top-left origin coordinate space.
    static func draw(isOn: Bool) {
        NSColor.black.set()

        // Stand.
        NSBezierPath(rect: NSRect(x: 7.5, y: 13, width: 3, height: 2)).fill()
        NSBezierPath(roundedRect: NSRect(x: 5, y: 14.5, width: 8, height: 1.5),
                     xRadius: 0.75, yRadius: 0.75).fill()

        guard isOn else {
            let outline = NSBezierPath(roundedRect: NSRect(x: 1.75, y: 2.75, width: 14.5, height: 10),
                                       xRadius: 1.75, yRadius: 1.75)
            outline.lineWidth = 1.5
            outline.stroke()
            return
        }

        NSBezierPath(roundedRect: NSRect(x: 1, y: 2, width: 16, height: 11.5),
                     xRadius: 2.25, yRadius: 2.25).fill()

        // Cut the sun out of the lit screen.
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current?.compositingOperation = .destinationOut
        let center = NSPoint(x: 9, y: 7.75)
        NSBezierPath(ovalIn: NSRect(x: center.x - 2.25, y: center.y - 2.25, width: 4.5, height: 4.5)).fill()
        let rays = NSBezierPath()
        for step in 0..<8 {
            let angle = CGFloat(step) * .pi / 4
            rays.move(to: NSPoint(x: center.x + cos(angle) * 3.25, y: center.y + sin(angle) * 3.25))
            rays.line(to: NSPoint(x: center.x + cos(angle) * 4.5, y: center.y + sin(angle) * 4.5))
        }
        rays.lineWidth = 1.2
        rays.lineCapStyle = .round
        rays.stroke()
        NSGraphicsContext.restoreGraphicsState()
    }
}
