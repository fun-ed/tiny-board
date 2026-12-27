import AppKit
import CoreGraphics
import CoreText
import Foundation
import ImageIO
import UniformTypeIdentifiers

let outputPath = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "docs/assets/overlay-click-through-demo.gif"
let outputURL = URL(fileURLWithPath: outputPath)
try FileManager.default.createDirectory(at: outputURL.deletingLastPathComponent(), withIntermediateDirectories: true)

let W = 960
let H = 580

struct FrameSpec {
    let duration: Double
    let render: (CGContext) -> Void
}

func makeContext() -> CGContext {
    let cs = CGColorSpace(name: CGColorSpace.sRGB)!
    let ctx = CGContext(
        data: nil,
        width: W,
        height: H,
        bitsPerComponent: 8,
        bytesPerRow: 0,
        space: cs,
        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
    )!
    // Flip to top-left origin
    ctx.translateBy(x: 0, y: CGFloat(H))
    ctx.scaleBy(x: 1, y: -1)
    ctx.setAllowsAntialiasing(true)
    ctx.setShouldAntialias(true)
    return ctx
}

func drawText(_ text: String, at point: CGPoint, size: CGFloat, color: CGColor, weight: String = "HelveticaNeue-Medium", ctx: CGContext) {
    let font = CTFontCreateWithName(weight as CFString, size, nil)
    let attrs: [NSAttributedString.Key: Any] = [
        NSAttributedString.Key(kCTFontAttributeName as String): font,
        NSAttributedString.Key(kCTForegroundColorAttributeName as String): color
    ]
    let line = CTLineCreateWithAttributedString(NSAttributedString(string: text, attributes: attrs))
    ctx.saveGState()
    ctx.translateBy(x: point.x, y: point.y + size)
    ctx.scaleBy(x: 1, y: -1)
    ctx.textPosition = .zero
    CTLineDraw(line, ctx)
    ctx.restoreGState()
}

func fillRounded(_ rect: CGRect, radius: CGFloat, color: CGColor, ctx: CGContext) {
    let path = CGPath(roundedRect: rect, cornerWidth: radius, cornerHeight: radius, transform: nil)
    ctx.setFillColor(color)
    ctx.addPath(path)
    ctx.fillPath()
}

func strokeRounded(_ rect: CGRect, radius: CGFloat, color: CGColor, width: CGFloat, ctx: CGContext) {
    let path = CGPath(roundedRect: rect, cornerWidth: radius, cornerHeight: radius, transform: nil)
    ctx.setStrokeColor(color)
    ctx.setLineWidth(width)
    ctx.addPath(path)
    ctx.strokePath()
}

func drawDesktopApp(buttonActive: Bool, counter: Int, ctx: CGContext) {
    // Desktop wallpaper gradient
    let cs = CGColorSpace(name: CGColorSpace.sRGB)!
    let bgGrad = CGGradient(
        colorsSpace: cs,
        colors: [
            CGColor(srgbRed: 0.11, green: 0.15, blue: 0.25, alpha: 1),
            CGColor(srgbRed: 0.08, green: 0.11, blue: 0.18, alpha: 1)
        ] as CFArray,
        locations: [0, 1]
    )!
    ctx.drawLinearGradient(bgGrad, start: CGPoint(x: 0, y: 0), end: CGPoint(x: CGFloat(W), y: CGFloat(H)), options: [])

    // Mock macOS menu bar
    ctx.setFillColor(CGColor(srgbRed: 0.07, green: 0.08, blue: 0.11, alpha: 0.92))
    ctx.fill(CGRect(x: 0, y: 0, width: CGFloat(W), height: 28))
    drawText("TinyBoard  Demo Desktop", at: CGPoint(x: 16, y: 6), size: 12, color: CGColor(gray: 0.88, alpha: 1), ctx: ctx)
    drawText("Screen 1  •  v0.3.2", at: CGPoint(x: CGFloat(W) - 135, y: 6), size: 11, color: CGColor(gray: 0.72, alpha: 1), ctx: ctx)

    // Mock underlying app window
    let winRect = CGRect(x: 90, y: 98, width: 780, height: 390)
    fillRounded(winRect, radius: 14, color: CGColor(srgbRed: 0.97, green: 0.98, blue: 0.99, alpha: 1), ctx: ctx)
    // Titlebar
    ctx.saveGState()
    ctx.addPath(CGPath(roundedRect: winRect, cornerWidth: 14, cornerHeight: 14, transform: nil))
    ctx.clip()
    ctx.setFillColor(CGColor(srgbRed: 0.91, green: 0.93, blue: 0.96, alpha: 1))
    ctx.fill(CGRect(x: winRect.minX, y: winRect.minY, width: winRect.width, height: 36))
    ctx.restoreGState()

    // Traffic lights
    let dotColors = [
        CGColor(srgbRed: 0.98, green: 0.38, blue: 0.36, alpha: 1),
        CGColor(srgbRed: 0.99, green: 0.74, blue: 0.18, alpha: 1),
        CGColor(srgbRed: 0.15, green: 0.79, blue: 0.25, alpha: 1)
    ]
    for (i, c) in dotColors.enumerated() {
        ctx.setFillColor(c)
        ctx.fillEllipse(in: CGRect(x: winRect.minX + 16 + CGFloat(i) * 20, y: winRect.minY + 12, width: 12, height: 12))
    }
    drawText("Underlying App (Browser / Slides / Terminal)", at: CGPoint(x: winRect.minX + 92, y: winRect.minY + 10), size: 13, color: CGColor(srgbRed: 0.22, green: 0.25, blue: 0.30, alpha: 1), weight: "HelveticaNeue-Bold", ctx: ctx)

    // Mock content cards
    fillRounded(CGRect(x: 128, y: 168, width: 320, height: 140), radius: 10, color: CGColor(srgbRed: 0.92, green: 0.95, blue: 0.99, alpha: 1), ctx: ctx)
    drawText("Product Roadmap", at: CGPoint(x: 148, y: 186), size: 16, color: CGColor(srgbRed: 0.10, green: 0.22, blue: 0.45, alpha: 1), weight: "HelveticaNeue-Bold", ctx: ctx)
    fillRounded(CGRect(x: 148, y: 222, width: 220, height: 12), radius: 6, color: CGColor(srgbRed: 0.75, green: 0.83, blue: 0.94, alpha: 1), ctx: ctx)
    fillRounded(CGRect(x: 148, y: 246, width: 180, height: 12), radius: 6, color: CGColor(srgbRed: 0.75, green: 0.83, blue: 0.94, alpha: 1), ctx: ctx)
    fillRounded(CGRect(x: 148, y: 270, width: 250, height: 12), radius: 6, color: CGColor(srgbRed: 0.75, green: 0.83, blue: 0.94, alpha: 1), ctx: ctx)

    // Interactive button on underlying app
    let btnRect = CGRect(x: 128, y: 342, width: 220, height: 50)
    let btnColor = buttonActive
        ? CGColor(srgbRed: 0.13, green: 0.70, blue: 0.36, alpha: 1)
        : CGColor(srgbRed: 0.20, green: 0.47, blue: 0.96, alpha: 1)
    fillRounded(btnRect, radius: 10, color: btnColor, ctx: ctx)
    drawText(buttonActive ? "Clicked! (\(counter))" : "Click Underlying Button", at: CGPoint(x: 152, y: 356), size: 15, color: CGColor(gray: 1, alpha: 1), weight: "HelveticaNeue-Bold", ctx: ctx)

    // Right side code/metrics card
    fillRounded(CGRect(x: 492, y: 168, width: 340, height: 224), radius: 10, color: CGColor(srgbRed: 0.94, green: 0.95, blue: 0.97, alpha: 1), ctx: ctx)
    drawText("Live Demo Metrics", at: CGPoint(x: 514, y: 186), size: 15, color: CGColor(srgbRed: 0.18, green: 0.21, blue: 0.27, alpha: 1), weight: "HelveticaNeue-Bold", ctx: ctx)
    let bars: [(CGFloat, CGColor)] = [
        (240, CGColor(srgbRed: 0.23, green: 0.51, blue: 0.96, alpha: 0.85)),
        (170, CGColor(srgbRed: 0.13, green: 0.77, blue: 0.37, alpha: 0.85)),
        (275, CGColor(srgbRed: 0.98, green: 0.57, blue: 0.14, alpha: 0.85)),
        (205, CGColor(srgbRed: 0.66, green: 0.33, blue: 0.97, alpha: 0.85))
    ]
    for (i, bar) in bars.enumerated() {
        fillRounded(CGRect(x: 514, y: 226 + CGFloat(i) * 34, width: bar.0, height: 18), radius: 6, color: bar.1, ctx: ctx)
    }
}

func drawOverlayToolbar(clickThrough: Bool, ctx: CGContext) {
    let pill = CGRect(x: 205, y: 40, width: 550, height: 42)
    fillRounded(pill, radius: 21, color: CGColor(srgbRed: 0.12, green: 0.14, blue: 0.18, alpha: 0.88), ctx: ctx)
    strokeRounded(pill, radius: 21, color: CGColor(gray: 1, alpha: 0.22), width: 1, ctx: ctx)

    let labels = ["V", "P", "H", "L", "A", "R", "O", "T", "E"]
    for (i, lbl) in labels.enumerated() {
        let bx = pill.minX + 16 + CGFloat(i) * 32
        let active = !clickThrough && lbl == "P"
        if active {
            fillRounded(CGRect(x: bx - 4, y: pill.minY + 7, width: 26, height: 28), radius: 6, color: CGColor(srgbRed: 0.23, green: 0.51, blue: 0.96, alpha: 0.55), ctx: ctx)
        }
        drawText(lbl, at: CGPoint(x: bx + 4, y: pill.minY + 13), size: 13, color: CGColor(gray: 0.95, alpha: 1), weight: "HelveticaNeue-Bold", ctx: ctx)
    }

    // Mode pill inside toolbar
    let modeRect = CGRect(x: pill.minX + 318, y: pill.minY + 8, width: 138, height: 26)
    let modeColor = clickThrough
        ? CGColor(srgbRed: 0.98, green: 0.57, blue: 0.14, alpha: 0.90)
        : CGColor(srgbRed: 0.18, green: 0.50, blue: 0.96, alpha: 0.90)
    fillRounded(modeRect, radius: 13, color: modeColor, ctx: ctx)
    drawText(clickThrough ? "Click-Through ON" : "Drawing Mode", at: CGPoint(x: modeRect.minX + (clickThrough ? 14 : 22), y: modeRect.minY + 6), size: 11.5, color: CGColor(gray: 1, alpha: 1), weight: "HelveticaNeue-Bold", ctx: ctx)

    drawText("Save  •  Esc", at: CGPoint(x: pill.maxX - 82, y: pill.minY + 13), size: 11, color: CGColor(gray: 0.85, alpha: 1), ctx: ctx)
}

func drawAnnotations(progress: Double, ctx: CGContext) {
    // 1. Circle highlight around Product Roadmap
    if progress >= 0.2 {
        ctx.setStrokeColor(CGColor(srgbRed: 0.94, green: 0.27, blue: 0.27, alpha: 1))
        ctx.setLineWidth(4.5)
        ctx.strokeEllipse(in: CGRect(x: 118, y: 158, width: 340, height: 158))
    }

    // 2. Pen stroke arrow pointing toward button
    if progress >= 0.45 {
        ctx.setStrokeColor(CGColor(srgbRed: 0.98, green: 0.57, blue: 0.14, alpha: 1))
        ctx.setLineWidth(4.5)
        ctx.setLineCap(.round)
        ctx.move(to: CGPoint(x: 472, y: 310))
        ctx.addLine(to: CGPoint(x: 364, y: 362))
        ctx.strokePath()
        // Arrowhead
        let tip = CGPoint(x: 358, y: 365)
        ctx.setFillColor(CGColor(srgbRed: 0.98, green: 0.57, blue: 0.14, alpha: 1))
        ctx.move(to: tip)
        ctx.addLine(to: CGPoint(x: 379, y: 368))
        ctx.addLine(to: CGPoint(x: 372, y: 350))
        ctx.closePath()
        ctx.fillPath()
    }

    // 3. Rectangle & Text box annotation
    if progress >= 0.7 {
        strokeRounded(CGRect(x: 484, y: 160, width: 356, height: 240), radius: 10, color: CGColor(srgbRed: 0.23, green: 0.51, blue: 0.96, alpha: 1), width: 4, ctx: ctx)
        let note = CGRect(x: 500, y: 414, width: 220, height: 34)
        fillRounded(note, radius: 8, color: CGColor(srgbRed: 0.08, green: 0.09, blue: 0.12, alpha: 0.88), ctx: ctx)
        drawText("Check this metric!", at: CGPoint(x: 518, y: 422), size: 14, color: CGColor(gray: 1, alpha: 1), weight: "HelveticaNeue-Bold", ctx: ctx)
    }

    // 4. Extra stroke drawn after resuming from Click-Through
    if progress >= 1.0 {
        ctx.setStrokeColor(CGColor(srgbRed: 0.13, green: 0.77, blue: 0.37, alpha: 1))
        ctx.setLineWidth(5)
        ctx.setLineCap(.round)
        ctx.move(to: CGPoint(x: 120, y: 416))
        ctx.addQuadCurve(to: CGPoint(x: 350, y: 412), control: CGPoint(x: 235, y: 432))
        ctx.strokePath()
    }
}

func drawCursor(at p: CGPoint, crosshair: Bool, clicking: Bool, ctx: CGContext) {
    if clicking {
        ctx.setStrokeColor(CGColor(srgbRed: 0.98, green: 0.57, blue: 0.14, alpha: 0.85))
        ctx.setLineWidth(3)
        ctx.strokeEllipse(in: CGRect(x: p.x - 16, y: p.y - 16, width: 32, height: 32))
    }
    if crosshair {
        ctx.setStrokeColor(CGColor(srgbRed: 0.1, green: 0.1, blue: 0.12, alpha: 0.9))
        ctx.setLineWidth(2.5)
        ctx.move(to: CGPoint(x: p.x - 10, y: p.y))
        ctx.addLine(to: CGPoint(x: p.x + 10, y: p.y))
        ctx.move(to: CGPoint(x: p.x, y: p.y - 10))
        ctx.addLine(to: CGPoint(x: p.x, y: p.y + 10))
        ctx.strokePath()
        ctx.setStrokeColor(CGColor(gray: 1, alpha: 1))
        ctx.setLineWidth(1.2)
        ctx.move(to: CGPoint(x: p.x - 10, y: p.y))
        ctx.addLine(to: CGPoint(x: p.x + 10, y: p.y))
        ctx.move(to: CGPoint(x: p.x, y: p.y - 10))
        ctx.addLine(to: CGPoint(x: p.x, y: p.y + 10))
        ctx.strokePath()
    } else {
        // Classic pointer arrow
        ctx.saveGState()
        ctx.translateBy(x: p.x, y: p.y)
        ctx.setFillColor(CGColor(srgbRed: 0.08, green: 0.09, blue: 0.11, alpha: 1))
        ctx.setStrokeColor(CGColor(gray: 1, alpha: 1))
        ctx.setLineWidth(1.8)
        let arrow = CGMutablePath()
        arrow.move(to: .zero)
        arrow.addLine(to: CGPoint(x: 0, y: 20))
        arrow.addLine(to: CGPoint(x: 5, y: 15))
        arrow.addLine(to: CGPoint(x: 11, y: 24))
        arrow.addLine(to: CGPoint(x: 14, y: 22))
        arrow.addLine(to: CGPoint(x: 8, y: 13))
        arrow.addLine(to: CGPoint(x: 15, y: 13))
        arrow.closeSubpath()
        ctx.addPath(arrow)
        ctx.fillPath()
        ctx.addPath(arrow)
        ctx.strokePath()
        ctx.restoreGState()
    }
}

func drawStepBanner(step: String, title: String, keycap: String?, ctx: CGContext) {
    let banner = CGRect(x: 28, y: CGFloat(H) - 64, width: CGFloat(W) - 56, height: 44)
    fillRounded(banner, radius: 12, color: CGColor(srgbRed: 0.06, green: 0.08, blue: 0.13, alpha: 0.90), ctx: ctx)
    strokeRounded(banner, radius: 12, color: CGColor(gray: 1, alpha: 0.16), width: 1, ctx: ctx)

    let badge = CGRect(x: banner.minX + 12, y: banner.minY + 9, width: 68, height: 26)
    fillRounded(badge, radius: 7, color: CGColor(srgbRed: 0.23, green: 0.51, blue: 0.96, alpha: 1), ctx: ctx)
    drawText(step, at: CGPoint(x: badge.minX + 12, y: badge.minY + 6), size: 12, color: CGColor(gray: 1, alpha: 1), weight: "HelveticaNeue-Bold", ctx: ctx)

    drawText(title, at: CGPoint(x: badge.maxX + 14, y: banner.minY + 13), size: 14, color: CGColor(gray: 0.96, alpha: 1), weight: "HelveticaNeue-Medium", ctx: ctx)

    if let keycap {
        let kw = max(CGFloat(keycap.count) * 11 + 26, 70)
        let krect = CGRect(x: banner.maxX - kw - 12, y: banner.minY + 8, width: kw, height: 28)
        fillRounded(krect, radius: 7, color: CGColor(gray: 1, alpha: 0.18), ctx: ctx)
        strokeRounded(krect, radius: 7, color: CGColor(gray: 1, alpha: 0.45), width: 1, ctx: ctx)
        drawText(keycap, at: CGPoint(x: krect.minX + 14, y: krect.minY + 6), size: 12.5, color: CGColor(gray: 1, alpha: 1), weight: "HelveticaNeue-Bold", ctx: ctx)
    }
}

func drawActiveBorder(ctx: CGContext) {
    ctx.saveGState()
    ctx.setStrokeColor(CGColor(srgbRed: 0.23, green: 0.51, blue: 0.96, alpha: 0.85))
    ctx.setLineWidth(5)
    ctx.stroke(CGRect(x: 2.5, y: 2.5, width: CGFloat(W) - 5, height: CGFloat(H) - 5))
    ctx.restoreGState()
}

let frames: [FrameSpec] = [
    FrameSpec(duration: 1.4) { ctx in
        drawDesktopApp(buttonActive: false, counter: 0, ctx: ctx)
        drawCursor(at: CGPoint(x: 420, y: 260), crosshair: false, clicking: false, ctx: ctx)
        drawStepBanner(step: "STEP 1", title: "Press shortcut to open Transparent Screen Overlay", keycap: "⌃⇧D", ctx: ctx)
    },
    FrameSpec(duration: 1.1) { ctx in
        drawDesktopApp(buttonActive: false, counter: 0, ctx: ctx)
        drawActiveBorder(ctx: ctx)
        drawOverlayToolbar(clickThrough: false, ctx: ctx)
        drawAnnotations(progress: 0.2, ctx: ctx)
        drawCursor(at: CGPoint(x: 445, y: 240), crosshair: true, clicking: false, ctx: ctx)
        drawStepBanner(step: "STEP 2", title: "Blue border active — draw circle / pen / shapes on screen", keycap: "P / O", ctx: ctx)
    },
    FrameSpec(duration: 1.1) { ctx in
        drawDesktopApp(buttonActive: false, counter: 0, ctx: ctx)
        drawActiveBorder(ctx: ctx)
        drawOverlayToolbar(clickThrough: false, ctx: ctx)
        drawAnnotations(progress: 0.45, ctx: ctx)
        drawCursor(at: CGPoint(x: 364, y: 362), crosshair: true, clicking: false, ctx: ctx)
        drawStepBanner(step: "STEP 2", title: "Add arrow pointing directly to the target button", keycap: "A", ctx: ctx)
    },
    FrameSpec(duration: 1.2) { ctx in
        drawDesktopApp(buttonActive: false, counter: 0, ctx: ctx)
        drawActiveBorder(ctx: ctx)
        drawOverlayToolbar(clickThrough: false, ctx: ctx)
        drawAnnotations(progress: 0.7, ctx: ctx)
        drawCursor(at: CGPoint(x: 690, y: 425), crosshair: true, clicking: false, ctx: ctx)
        drawStepBanner(step: "STEP 2", title: "Highlight area with rectangle and text box note", keycap: "R / T", ctx: ctx)
    },
    FrameSpec(duration: 1.2) { ctx in
        drawDesktopApp(buttonActive: false, counter: 0, ctx: ctx)
        drawOverlayToolbar(clickThrough: true, ctx: ctx)
        drawAnnotations(progress: 0.7, ctx: ctx)
        drawCursor(at: CGPoint(x: 240, y: 365), crosshair: false, clicking: false, ctx: ctx)
        drawStepBanner(step: "STEP 3", title: "Toggle Click-Through — annotations stay visible!", keycap: "Tab / ⌃⇧X", ctx: ctx)
    },
    FrameSpec(duration: 1.2) { ctx in
        drawDesktopApp(buttonActive: true, counter: 1, ctx: ctx)
        drawOverlayToolbar(clickThrough: true, ctx: ctx)
        drawAnnotations(progress: 0.7, ctx: ctx)
        drawCursor(at: CGPoint(x: 240, y: 365), crosshair: false, clicking: true, ctx: ctx)
        drawStepBanner(step: "STEP 3", title: "Click the underlying app button seamlessly!", keycap: "Click-Through", ctx: ctx)
    },
    FrameSpec(duration: 1.3) { ctx in
        drawDesktopApp(buttonActive: true, counter: 1, ctx: ctx)
        drawActiveBorder(ctx: ctx)
        drawOverlayToolbar(clickThrough: false, ctx: ctx)
        drawAnnotations(progress: 1.0, ctx: ctx)
        drawCursor(at: CGPoint(x: 350, y: 412), crosshair: true, clicking: false, ctx: ctx)
        drawStepBanner(step: "STEP 4", title: "Press Ctrl+Shift+X again to resume drawing", keycap: "⌃⇧X", ctx: ctx)
    },
    FrameSpec(duration: 1.6) { ctx in
        drawDesktopApp(buttonActive: true, counter: 1, ctx: ctx)
        drawOverlayToolbar(clickThrough: false, ctx: ctx)
        drawAnnotations(progress: 1.0, ctx: ctx)
        let saved = CGRect(x: 345, y: 262, width: 270, height: 54)
        fillRounded(saved, radius: 14, color: CGColor(srgbRed: 0.08, green: 0.09, blue: 0.12, alpha: 0.90), ctx: ctx)
        strokeRounded(saved, radius: 14, color: CGColor(srgbRed: 0.13, green: 0.77, blue: 0.37, alpha: 0.9), width: 1.5, ctx: ctx)
        drawText("Saved Composite Screenshot!", at: CGPoint(x: 374, y: 280), size: 15, color: CGColor(gray: 1, alpha: 1), weight: "HelveticaNeue-Bold", ctx: ctx)
        drawStepBanner(step: "STEP 5", title: "Save or copy screen + drawings as PNG / JPEG", keycap: "⌘S / ⌘C", ctx: ctx)
    }
]

guard let dest = CGImageDestinationCreateWithURL(
    outputURL as CFURL,
    UTType.gif.identifier as CFString,
    frames.count,
    nil
) else {
    fatalError("Failed to create GIF destination")
}

let fileProps: [CFString: Any] = [
    kCGImagePropertyGIFDictionary: [
        kCGImagePropertyGIFLoopCount: 0
    ]
]
CGImageDestinationSetProperties(dest, fileProps as CFDictionary)

for frame in frames {
    let ctx = makeContext()
    frame.render(ctx)
    guard let img = ctx.makeImage() else { continue }
    let frameProps: [CFString: Any] = [
        kCGImagePropertyGIFDictionary: [
            kCGImagePropertyGIFDelayTime: frame.duration
        ]
    ]
    CGImageDestinationAddImage(dest, img, frameProps as CFDictionary)
}

guard CGImageDestinationFinalize(dest) else {
    fatalError("Failed to finalize GIF")
}

print("[generate-demo-gif] OK: \(outputURL.path)")
