import AppKit
import CoreGraphics
import Foundation
import ImageIO
import UniformTypeIdentifiers

let outputDir = URL(fileURLWithPath: CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "Resources", isDirectory: true)
let iconsetURL = outputDir.appendingPathComponent("AppIcon.iconset", isDirectory: true)
let icnsURL = outputDir.appendingPathComponent("AppIcon.icns")

try FileManager.default.createDirectory(at: iconsetURL, withIntermediateDirectories: true)

func renderIcon(size: Int) -> CGImage {
    let s = CGFloat(size)
    let colorSpace = CGColorSpace(name: CGColorSpace.sRGB)!
    let ctx = CGContext(
        data: nil,
        width: size,
        height: size,
        bitsPerComponent: 8,
        bytesPerRow: 0,
        space: colorSpace,
        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
    )!

    ctx.setAllowsAntialiasing(true)
    ctx.setShouldAntialias(true)

    // macOS rounded squircle background with soft inset
    let inset = s * 0.08
    let rect = CGRect(x: inset, y: inset, width: s - inset * 2, height: s - inset * 2)
    let cornerRadius = rect.width * 0.225
    let squircle = CGPath(roundedRect: rect, cornerWidth: cornerRadius, cornerHeight: cornerRadius, transform: nil)

    ctx.saveGState()
    ctx.setShadow(offset: CGSize(width: 0, height: -s * 0.015), blur: s * 0.03, color: CGColor(gray: 0, alpha: 0.28))
    ctx.addPath(squircle)
    ctx.setFillColor(CGColor(srgbRed: 0.09, green: 0.14, blue: 0.28, alpha: 1.0))
    ctx.fillPath()
    ctx.restoreGState()

    // Gradient fill clipped to squircle
    ctx.saveGState()
    ctx.addPath(squircle)
    ctx.clip()

    let gradientColors = [
        CGColor(srgbRed: 0.12, green: 0.24, blue: 0.56, alpha: 1.0),
        CGColor(srgbRed: 0.06, green: 0.12, blue: 0.24, alpha: 1.0)
    ] as CFArray
    let gradient = CGGradient(colorsSpace: colorSpace, colors: gradientColors, locations: [0.0, 1.0])!
    ctx.drawLinearGradient(
        gradient,
        start: CGPoint(x: rect.minX, y: rect.maxY),
        end: CGPoint(x: rect.maxX, y: rect.minY),
        options: []
    )

    // Subtle dot grid inside whiteboard card
    let boardInset = s * 0.19
    let boardRect = CGRect(x: boardInset, y: boardInset, width: s - boardInset * 2, height: s - boardInset * 2)
    let boardPath = CGPath(roundedRect: boardRect, cornerWidth: s * 0.065, cornerHeight: s * 0.065, transform: nil)

    ctx.saveGState()
    ctx.setShadow(offset: CGSize(width: 0, height: -s * 0.012), blur: s * 0.025, color: CGColor(gray: 0, alpha: 0.25))
    ctx.addPath(boardPath)
    ctx.setFillColor(CGColor(srgbRed: 0.985, green: 0.99, blue: 1.0, alpha: 1.0))
    ctx.fillPath()
    ctx.restoreGState()

    ctx.saveGState()
    ctx.addPath(boardPath)
    ctx.clip()

    // Dot grid
    ctx.setFillColor(CGColor(srgbRed: 0.78, green: 0.83, blue: 0.90, alpha: 0.9))
    let step = boardRect.width / 6.0
    let dotR = max(s * 0.008, 0.8)
    var y = boardRect.minY + step
    while y < boardRect.maxY - step * 0.3 {
        var x = boardRect.minX + step
        while x < boardRect.maxX - step * 0.3 {
            ctx.fillEllipse(in: CGRect(x: x - dotR, y: y - dotR, width: dotR * 2, height: dotR * 2))
            x += step
        }
        y += step
    }

    // Blue circle annotation
    ctx.setStrokeColor(CGColor(srgbRed: 0.18, green: 0.50, blue: 0.96, alpha: 1.0))
    ctx.setLineWidth(s * 0.032)
    let circleRect = CGRect(x: s * 0.27, y: s * 0.44, width: s * 0.23, height: s * 0.23)
    ctx.setFillColor(CGColor(srgbRed: 0.18, green: 0.50, blue: 0.96, alpha: 0.16))
    ctx.fillEllipse(in: circleRect)
    ctx.strokeEllipse(in: circleRect)

    // Orange rounded square annotation
    let sqRect = CGRect(x: s * 0.50, y: s * 0.27, width: s * 0.22, height: s * 0.20)
    let sqPath = CGPath(roundedRect: sqRect, cornerWidth: s * 0.025, cornerHeight: s * 0.025, transform: nil)
    ctx.setFillColor(CGColor(srgbRed: 0.98, green: 0.54, blue: 0.14, alpha: 0.18))
    ctx.addPath(sqPath)
    ctx.fillPath()
    ctx.setStrokeColor(CGColor(srgbRed: 0.98, green: 0.54, blue: 0.14, alpha: 1.0))
    ctx.setLineWidth(s * 0.028)
    ctx.addPath(sqPath)
    ctx.strokePath()

    // Coral freehand whiteboard pen stroke
    let penPath = CGMutablePath()
    penPath.move(to: CGPoint(x: s * 0.28, y: s * 0.34))
    penPath.addCurve(
        to: CGPoint(x: s * 0.68, y: s * 0.66),
        control1: CGPoint(x: s * 0.42, y: s * 0.24),
        control2: CGPoint(x: s * 0.48, y: s * 0.72)
    )
    ctx.setStrokeColor(CGColor(srgbRed: 0.94, green: 0.27, blue: 0.31, alpha: 1.0))
    ctx.setLineWidth(s * 0.042)
    ctx.setLineCap(.round)
    ctx.addPath(penPath)
    ctx.strokePath()

    ctx.restoreGState()

    // Diagonal stylus / marker badge at bottom-right
    ctx.saveGState()
    ctx.translateBy(x: s * 0.74, y: s * 0.73)
    ctx.rotate(by: -CGFloat.pi / 4.0)
    let penW = s * 0.08
    let penH = s * 0.28
    let body = CGRect(x: -penW / 2, y: -penH / 2, width: penW, height: penH)
    let bodyPath = CGPath(roundedRect: body, cornerWidth: penW * 0.3, cornerHeight: penW * 0.3, transform: nil)
    ctx.setShadow(offset: CGSize(width: 0, height: -s * 0.01), blur: s * 0.02, color: CGColor(gray: 0, alpha: 0.32))
    ctx.addPath(bodyPath)
    ctx.setFillColor(CGColor(srgbRed: 0.98, green: 0.80, blue: 0.08, alpha: 1.0))
    ctx.fillPath()

    let tipPath = CGMutablePath()
    tipPath.move(to: CGPoint(x: -penW / 2, y: -penH / 2))
    tipPath.addLine(to: CGPoint(x: penW / 2, y: -penH / 2))
    tipPath.addLine(to: CGPoint(x: 0, y: -penH / 2 - s * 0.075))
    tipPath.closeSubpath()
    ctx.setFillColor(CGColor(srgbRed: 0.94, green: 0.27, blue: 0.31, alpha: 1.0))
    ctx.addPath(tipPath)
    ctx.fillPath()
    ctx.restoreGState()

    ctx.restoreGState()

    // Crisp outer border highlight
    ctx.setStrokeColor(CGColor(gray: 1.0, alpha: 0.16))
    ctx.setLineWidth(max(s * 0.008, 1.0))
    ctx.addPath(squircle)
    ctx.strokePath()

    return ctx.makeImage()!
}

func savePNG(_ image: CGImage, to url: URL) throws {
    guard let dest = CGImageDestinationCreateWithURL(url as CFURL, UTType.png.identifier as CFString, 1, nil) else {
        throw NSError(domain: "generate-icon", code: 1)
    }
    CGImageDestinationAddImage(dest, image, nil)
    if !CGImageDestinationFinalize(dest) {
        throw NSError(domain: "generate-icon", code: 2)
    }
}

let specs: [(type: String, size: Int)] = [
    ("icp4", 16),   // 16x16
    ("ic11", 32),   // 16x16@2x
    ("icp5", 32),   // 32x32
    ("ic12", 64),   // 32x32@2x
    ("ic07", 128),  // 128x128
    ("ic13", 256),  // 128x128@2x
    ("ic08", 256),  // 256x256
    ("ic14", 512),  // 256x256@2x
    ("ic09", 512),  // 512x512
    ("ic10", 1024)  // 512x512@2x
]

func pngData(for image: CGImage) throws -> Data {
    let data = NSMutableData()
    guard let dest = CGImageDestinationCreateWithData(data, UTType.png.identifier as CFString, 1, nil) else {
        throw NSError(domain: "generate-icon", code: 1)
    }
    CGImageDestinationAddImage(dest, image, nil)
    if !CGImageDestinationFinalize(dest) {
        throw NSError(domain: "generate-icon", code: 2)
    }
    return data as Data
}

func appendUInt32BE(_ value: UInt32, to data: inout Data) {
    var be = value.bigEndian
    withUnsafeBytes(of: &be) { data.append(contentsOf: $0) }
}

var body = Data()
for spec in specs {
    let img = renderIcon(size: spec.size)
    let png = try pngData(for: img)
    body.append(contentsOf: spec.type.utf8)
    appendUInt32BE(UInt32(8 + png.count), to: &body)
    body.append(png)
}

var icns = Data()
icns.append(contentsOf: "icns".utf8)
appendUInt32BE(UInt32(8 + body.count), to: &icns)
icns.append(body)
try icns.write(to: icnsURL, options: .atomic)

// Keep generated icns, remove temporary iconset directory if present.
try? FileManager.default.removeItem(at: iconsetURL)
print("[generate-icon] OK: \(icnsURL.path) (\(icns.count) bytes)")
