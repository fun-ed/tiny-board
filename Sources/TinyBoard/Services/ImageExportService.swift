import AppKit
import CoreGraphics
import CoreText
import Foundation
import ImageIO
import UniformTypeIdentifiers

public enum ImageExportError: Error, LocalizedError {
    case contextCreationFailed
    case imageEncodingFailed
    case writeFailed(String)

    public var errorDescription: String? {
        switch self {
        case .contextCreationFailed:
            return "Failed to create graphics context for rendering."
        case .imageEncodingFailed:
            return "Failed to encode rendered image."
        case let .writeFailed(message):
            return "Failed to save image: \(message)"
        }
    }
}

public enum ImageExportService {
    public static func renderComposite(
        baseImage: CGImage?,
        canvasSize: CGSize,
        background: WhiteboardBackground,
        items: [AnnotationItem],
        scale: CGFloat = 1.0
    ) throws -> CGImage {
        let pixelWidth = max(Int((canvasSize.width * scale).rounded()), 1)
        let pixelHeight = max(Int((canvasSize.height * scale).rounded()), 1)

        guard let colorSpace = CGColorSpace(name: CGColorSpace.sRGB),
              let ctx = CGContext(
                data: nil,
                width: pixelWidth,
                height: pixelHeight,
                bitsPerComponent: 8,
                bytesPerRow: 0,
                space: colorSpace,
                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
              ) else {
            throw ImageExportError.contextCreationFailed
        }

        // Flip to top-left origin so drawing matches SwiftUI Canvas coordinates.
        ctx.translateBy(x: 0, y: CGFloat(pixelHeight))
        ctx.scaleBy(x: scale, y: -scale)

        let bounds = CGRect(origin: .zero, size: canvasSize)
        drawBackground(background, baseImage: baseImage, in: bounds, ctx: ctx)

        ctx.setLineCap(.round)
        ctx.setLineJoin(.round)
        for item in items {
            draw(item: item, in: ctx)
        }

        guard let rendered = ctx.makeImage() else {
            throw ImageExportError.contextCreationFailed
        }
        return rendered
    }

    public static func encode(
        image: CGImage,
        format: ExportImageFormat,
        jpegQuality: Double = 0.92
    ) throws -> Data {
        let data = NSMutableData()
        let uti: CFString = format == .png ? UTType.png.identifier as CFString : UTType.jpeg.identifier as CFString
        guard let dest = CGImageDestinationCreateWithData(data, uti, 1, nil) else {
            throw ImageExportError.imageEncodingFailed
        }
        var options: [CFString: Any] = [:]
        if format == .jpeg {
            options[kCGImageDestinationLossyCompressionQuality] = min(max(jpegQuality, 0.1), 1.0)
        }
        CGImageDestinationAddImage(dest, image, options as CFDictionary)
        guard CGImageDestinationFinalize(dest) else {
            throw ImageExportError.imageEncodingFailed
        }
        return data as Data
    }

    public static func timestampedFilename(format: ExportImageFormat, date: Date = Date()) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd-HHmmss"
        formatter.locale = Locale(identifier: "en_US_POSIX")
        return "TinyBoard-\(formatter.string(from: date)).\(format.fileExtension)"
    }

    public static func save(
        image: CGImage,
        to url: URL,
        format: ExportImageFormat,
        jpegQuality: Double = 0.92
    ) throws {
        let data = try encode(image: image, format: format, jpegQuality: jpegQuality)
        do {
            try FileManager.default.createDirectory(
                at: url.deletingLastPathComponent(),
                withIntermediateDirectories: true
            )
            try data.write(to: url, options: .atomic)
        } catch {
            throw ImageExportError.writeFailed(error.localizedDescription)
        }
    }

    @MainActor
    public static func copyToClipboard(image: CGImage) {
        let nsImage = NSImage(cgImage: image, size: NSSize(width: image.width, height: image.height))
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.writeObjects([nsImage])
    }

    public static func drawBackground(
        _ background: WhiteboardBackground,
        baseImage: CGImage?,
        in rect: CGRect,
        ctx: CGContext
    ) {
        switch background {
        case .image:
            if let baseImage {
                ctx.saveGState()
                ctx.translateBy(x: 0, y: rect.height)
                ctx.scaleBy(x: 1, y: -1)
                ctx.draw(baseImage, in: rect)
                ctx.restoreGState()
            } else {
                ctx.setFillColor(RGBAColor.white.cgColor)
                ctx.fill(rect)
            }
        case .white:
            ctx.setFillColor(RGBAColor.white.cgColor)
            ctx.fill(rect)
        case .dark:
            ctx.setFillColor(RGBAColor(red: 0.11, green: 0.12, blue: 0.14).cgColor)
            ctx.fill(rect)
        case .grid:
            ctx.setFillColor(RGBAColor.white.cgColor)
            ctx.fill(rect)
            ctx.saveGState()
            ctx.setStrokeColor(RGBAColor(red: 0.88, green: 0.90, blue: 0.93).cgColor)
            ctx.setLineWidth(1.0)
            let spacing: CGFloat = 32
            var x: CGFloat = spacing
            while x < rect.width {
                ctx.move(to: CGPoint(x: x, y: 0))
                ctx.addLine(to: CGPoint(x: x, y: rect.height))
                x += spacing
            }
            var y: CGFloat = spacing
            while y < rect.height {
                ctx.move(to: CGPoint(x: 0, y: y))
                ctx.addLine(to: CGPoint(x: rect.width, y: y))
                y += spacing
            }
            ctx.strokePath()
            ctx.restoreGState()
        case .dotGrid:
            ctx.setFillColor(RGBAColor(red: 0.985, green: 0.988, blue: 0.992).cgColor)
            ctx.fill(rect)
            ctx.saveGState()
            ctx.setFillColor(RGBAColor(red: 0.78, green: 0.81, blue: 0.86).cgColor)
            let spacing: CGFloat = 28
            let radius: CGFloat = 1.6
            var y: CGFloat = spacing
            while y < rect.height {
                var x: CGFloat = spacing
                while x < rect.width {
                    ctx.fillEllipse(in: CGRect(x: x - radius, y: y - radius, width: radius * 2, height: radius * 2))
                    x += spacing
                }
                y += spacing
            }
            ctx.restoreGState()
        }
    }

    public static func draw(item: AnnotationItem, in ctx: CGContext) {
        ctx.saveGState()
        switch item.payload {
        case let .stroke(points, color, lineWidth, isHighlighter):
            guard let first = points.first else { break }
            let drawColor = isHighlighter ? color.withAlpha(0.35) : color
            ctx.setStrokeColor(drawColor.cgColor)
            ctx.setLineWidth(isHighlighter ? max(lineWidth * 3.5, 14) : lineWidth)
            ctx.setLineCap(isHighlighter ? .butt : .round)
            ctx.setLineJoin(.round)

            if points.count == 1 {
                let r = max(lineWidth / 2, 1.5)
                ctx.setFillColor(drawColor.cgColor)
                ctx.fillEllipse(in: CGRect(x: first.x - r, y: first.y - r, width: r * 2, height: r * 2))
            } else {
                let path = smoothPath(for: points)
                ctx.addPath(path)
                ctx.strokePath()
            }

        case let .line(start, end, color, lineWidth, hasArrow):
            ctx.setStrokeColor(color.cgColor)
            ctx.setFillColor(color.cgColor)
            ctx.setLineWidth(lineWidth)
            ctx.move(to: start.cgPoint)
            ctx.addLine(to: end.cgPoint)
            ctx.strokePath()
            if hasArrow {
                let arrowPath = arrowHeadPath(from: start.cgPoint, to: end.cgPoint, lineWidth: lineWidth)
                ctx.addPath(arrowPath)
                ctx.fillPath()
            }

        case let .rectangle(rect, color, lineWidth, isFilled, cornerRadius):
            let cgRect = rect.cgRect
            let radius = min(CGFloat(cornerRadius), min(cgRect.width, cgRect.height) / 2)
            let path = CGPath(roundedRect: cgRect, cornerWidth: radius, cornerHeight: radius, transform: nil)
            if isFilled {
                ctx.setFillColor(color.withAlpha(0.22).cgColor)
                ctx.addPath(path)
                ctx.fillPath()
            }
            ctx.setStrokeColor(color.cgColor)
            ctx.setLineWidth(lineWidth)
            ctx.addPath(path)
            ctx.strokePath()

        case let .ellipse(rect, color, lineWidth, isFilled):
            let cgRect = rect.cgRect
            if isFilled {
                ctx.setFillColor(color.withAlpha(0.22).cgColor)
                ctx.fillEllipse(in: cgRect)
            }
            ctx.setStrokeColor(color.cgColor)
            ctx.setLineWidth(lineWidth)
            ctx.strokeEllipse(in: cgRect)

        case let .text(origin, text, fontSize, color, hasBackground):
            guard !text.isEmpty else { break }
            let box = item.boundingBox.cgRect
            if hasBackground {
                let isLightText = (color.red * 0.299 + color.green * 0.587 + color.blue * 0.114) > 0.65
                let bgColor = isLightText
                    ? RGBAColor(red: 0.08, green: 0.09, blue: 0.12, alpha: 0.85)
                    : RGBAColor(red: 1.0, green: 1.0, blue: 1.0, alpha: 0.90)
                let pillPath = CGPath(roundedRect: box, cornerWidth: 8, cornerHeight: 8, transform: nil)
                ctx.setFillColor(bgColor.cgColor)
                ctx.addPath(pillPath)
                ctx.fillPath()
            }

            let font = CTFontCreateWithName("HelveticaNeue-Medium" as CFString, CGFloat(fontSize), nil)
            let attrs: [NSAttributedString.Key: Any] = [
                NSAttributedString.Key(kCTFontAttributeName as String): font,
                NSAttributedString.Key(kCTForegroundColorAttributeName as String): color.cgColor
            ]
            let lines = text.split(separator: "\n", omittingEmptySubsequences: false)
            let padX: CGFloat = hasBackground ? 10 : 4
            let padY: CGFloat = hasBackground ? 7 : 3
            let lineHeight = CGFloat(fontSize) * 1.35

            // Flip locally for CoreText baseline rendering inside top-left context.
            for (index, rawLine) in lines.enumerated() {
                let lineString = NSAttributedString(string: String(rawLine), attributes: attrs)
                let ctLine = CTLineCreateWithAttributedString(lineString)
                ctx.saveGState()
                let yTop = CGFloat(origin.y) + padY + CGFloat(index) * lineHeight + CGFloat(fontSize)
                ctx.translateBy(x: CGFloat(origin.x) + padX, y: yTop)
                ctx.scaleBy(x: 1, y: -1)
                ctx.textPosition = .zero
                CTLineDraw(ctLine, ctx)
                ctx.restoreGState()
            }
        }
        ctx.restoreGState()
    }

    public static func smoothPath(for points: [CanvasPoint]) -> CGPath {
        let path = CGMutablePath()
        guard let first = points.first else { return path }
        path.move(to: first.cgPoint)
        if points.count == 2 {
            path.addLine(to: points[1].cgPoint)
            return path
        }
        for i in 1..<(points.count - 1) {
            let current = points[i]
            let next = points[i + 1]
            let mid = CGPoint(x: (current.x + next.x) * 0.5, y: (current.y + next.y) * 0.5)
            path.addQuadCurve(to: mid, control: current.cgPoint)
        }
        if let last = points.last {
            path.addLine(to: last.cgPoint)
        }
        return path
    }

    public static func arrowHeadPath(from start: CGPoint, to end: CGPoint, lineWidth: Double) -> CGPath {
        let angle = atan2(end.y - start.y, end.x - start.x)
        let length = CGFloat(max(lineWidth * 3.8, 16))
        let wingAngle: CGFloat = .pi / 6.0

        let p1 = CGPoint(
            x: end.x - length * cos(angle - wingAngle),
            y: end.y - length * sin(angle - wingAngle)
        )
        let p2 = CGPoint(
            x: end.x - length * cos(angle + wingAngle),
            y: end.y - length * sin(angle + wingAngle)
        )

        let path = CGMutablePath()
        path.move(to: end)
        path.addLine(to: p1)
        path.addLine(to: p2)
        path.closeSubpath()
        return path
    }
}
