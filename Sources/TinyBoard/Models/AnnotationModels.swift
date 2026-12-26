import CoreGraphics
import Foundation

public struct RGBAColor: Sendable, Codable, Equatable, Hashable {
    public var red: Double
    public var green: Double
    public var blue: Double
    public var alpha: Double

    public init(red: Double, green: Double, blue: Double, alpha: Double = 1.0) {
        self.red = min(max(red, 0), 1)
        self.green = min(max(green, 0), 1)
        self.blue = min(max(blue, 0), 1)
        self.alpha = min(max(alpha, 0), 1)
    }

    public var cgColor: CGColor {
        CGColor(srgbRed: red, green: green, blue: blue, alpha: alpha)
    }

    public func withAlpha(_ newAlpha: Double) -> RGBAColor {
        RGBAColor(red: red, green: green, blue: blue, alpha: newAlpha)
    }

    public static let black = RGBAColor(red: 0.08, green: 0.08, blue: 0.09)
    public static let white = RGBAColor(red: 1.0, green: 1.0, blue: 1.0)
    public static let red = RGBAColor(red: 0.94, green: 0.27, blue: 0.27)
    public static let orange = RGBAColor(red: 0.98, green: 0.57, blue: 0.14)
    public static let yellow = RGBAColor(red: 0.98, green: 0.80, blue: 0.08)
    public static let green = RGBAColor(red: 0.13, green: 0.77, blue: 0.37)
    public static let blue = RGBAColor(red: 0.23, green: 0.51, blue: 0.96)
    public static let purple = RGBAColor(red: 0.66, green: 0.33, blue: 0.97)
    public static let pink = RGBAColor(red: 0.93, green: 0.28, blue: 0.60)
    public static let cyan = RGBAColor(red: 0.02, green: 0.71, blue: 0.83)

    public static let palette: [RGBAColor] = [
        .red, .orange, .yellow, .green, .cyan, .blue, .purple, .pink, .black, .white
    ]
}

public struct CanvasPoint: Sendable, Codable, Equatable {
    public var x: Double
    public var y: Double

    public init(x: Double, y: Double) {
        self.x = x
        self.y = y
    }

    public init(_ point: CGPoint) {
        self.x = Double(point.x)
        self.y = Double(point.y)
    }

    public var cgPoint: CGPoint {
        CGPoint(x: x, y: y)
    }

    public func translated(dx: Double, dy: Double) -> CanvasPoint {
        CanvasPoint(x: x + dx, y: y + dy)
    }

    public func distance(to other: CanvasPoint) -> Double {
        hypot(x - other.x, y - other.y)
    }
}

public struct CanvasRect: Sendable, Codable, Equatable {
    public var x: Double
    public var y: Double
    public var width: Double
    public var height: Double

    public init(x: Double, y: Double, width: Double, height: Double) {
        self.x = x
        self.y = y
        self.width = width
        self.height = height
    }

    public init(from start: CanvasPoint, to end: CanvasPoint, squareLocked: Bool = false) {
        let rawDX = end.x - start.x
        let rawDY = end.y - start.y
        let dx: Double
        let dy: Double
        if squareLocked {
            let side = max(abs(rawDX), abs(rawDY))
            dx = rawDX >= 0 ? side : -side
            dy = rawDY >= 0 ? side : -side
        } else {
            dx = rawDX
            dy = rawDY
        }
        let minX = min(start.x, start.x + dx)
        let minY = min(start.y, start.y + dy)
        self.x = minX
        self.y = minY
        self.width = abs(dx)
        self.height = abs(dy)
    }

    public var cgRect: CGRect {
        CGRect(x: x, y: y, width: width, height: height)
    }

    public func translated(dx: Double, dy: Double) -> CanvasRect {
        CanvasRect(x: x + dx, y: y + dy, width: width, height: height)
    }

    public func expanded(by margin: Double) -> CanvasRect {
        CanvasRect(x: x - margin, y: y - margin, width: width + margin * 2, height: height + margin * 2)
    }

    public func contains(_ point: CanvasPoint) -> Bool {
        point.x >= x && point.x <= x + width && point.y >= y && point.y <= y + height
    }
}

public enum DrawingTool: String, Sendable, Codable, CaseIterable, Identifiable {
    case select
    case pen
    case highlighter
    case line
    case arrow
    case rectangle
    case ellipse
    case text
    case eraser

    public var id: String { rawValue }

    public var label: String {
        switch self {
        case .select: return "Select"
        case .pen: return "Pen"
        case .highlighter: return "Highlighter"
        case .line: return "Line"
        case .arrow: return "Arrow"
        case .rectangle: return "Rectangle"
        case .ellipse: return "Circle"
        case .text: return "Text"
        case .eraser: return "Eraser"
        }
    }

    public var shortcutKey: String {
        switch self {
        case .select: return "V"
        case .pen: return "P"
        case .highlighter: return "H"
        case .line: return "L"
        case .arrow: return "A"
        case .rectangle: return "R"
        case .ellipse: return "O"
        case .text: return "T"
        case .eraser: return "E"
        }
    }

    public var systemImage: String {
        switch self {
        case .select: return "cursorarrow"
        case .pen: return "pencil.tip"
        case .highlighter: return "highlighter"
        case .line: return "line.diagonal"
        case .arrow: return "arrow.up.right"
        case .rectangle: return "rectangle"
        case .ellipse: return "circle"
        case .text: return "textbox"
        case .eraser: return "eraser"
        }
    }

    public static func from(keyCharacter: Character) -> DrawingTool? {
        switch keyCharacter.lowercased() {
        case "v": return .select
        case "p": return .pen
        case "h": return .highlighter
        case "l": return .line
        case "a": return .arrow
        case "r": return .rectangle
        case "o": return .ellipse
        case "t": return .text
        case "e": return .eraser
        default: return nil
        }
    }
}

public enum WhiteboardBackground: String, Sendable, Codable, CaseIterable, Identifiable {
    case image
    case white
    case dark
    case grid
    case dotGrid

    public var id: String { rawValue }

    public var label: String {
        switch self {
        case .image: return "Screenshot"
        case .white: return "White"
        case .dark: return "Dark"
        case .grid: return "Grid"
        case .dotGrid: return "Dot Grid"
        }
    }
}

public enum AnnotationPayload: Sendable, Codable, Equatable {
    case stroke(points: [CanvasPoint], color: RGBAColor, lineWidth: Double, isHighlighter: Bool)
    case line(start: CanvasPoint, end: CanvasPoint, color: RGBAColor, lineWidth: Double, hasArrow: Bool)
    case rectangle(rect: CanvasRect, color: RGBAColor, lineWidth: Double, isFilled: Bool, cornerRadius: Double)
    case ellipse(rect: CanvasRect, color: RGBAColor, lineWidth: Double, isFilled: Bool)
    case text(origin: CanvasPoint, text: String, fontSize: Double, color: RGBAColor, hasBackground: Bool)
}

public struct AnnotationItem: Sendable, Codable, Equatable, Identifiable {
    public let id: UUID
    public var payload: AnnotationPayload

    public init(id: UUID = UUID(), payload: AnnotationPayload) {
        self.id = id
        self.payload = payload
    }

    public func translated(dx: Double, dy: Double) -> AnnotationItem {
        let newPayload: AnnotationPayload
        switch payload {
        case let .stroke(points, color, lineWidth, isHighlighter):
            newPayload = .stroke(
                points: points.map { $0.translated(dx: dx, dy: dy) },
                color: color,
                lineWidth: lineWidth,
                isHighlighter: isHighlighter
            )
        case let .line(start, end, color, lineWidth, hasArrow):
            newPayload = .line(
                start: start.translated(dx: dx, dy: dy),
                end: end.translated(dx: dx, dy: dy),
                color: color,
                lineWidth: lineWidth,
                hasArrow: hasArrow
            )
        case let .rectangle(rect, color, lineWidth, isFilled, cornerRadius):
            newPayload = .rectangle(
                rect: rect.translated(dx: dx, dy: dy),
                color: color,
                lineWidth: lineWidth,
                isFilled: isFilled,
                cornerRadius: cornerRadius
            )
        case let .ellipse(rect, color, lineWidth, isFilled):
            newPayload = .ellipse(
                rect: rect.translated(dx: dx, dy: dy),
                color: color,
                lineWidth: lineWidth,
                isFilled: isFilled
            )
        case let .text(origin, text, fontSize, color, hasBackground):
            newPayload = .text(
                origin: origin.translated(dx: dx, dy: dy),
                text: text,
                fontSize: fontSize,
                color: color,
                hasBackground: hasBackground
            )
        }
        return AnnotationItem(id: id, payload: newPayload)
    }

    public var boundingBox: CanvasRect {
        switch payload {
        case let .stroke(points, _, lineWidth, _):
            guard let first = points.first else {
                return CanvasRect(x: 0, y: 0, width: 0, height: 0)
            }
            var minX = first.x
            var maxX = first.x
            var minY = first.y
            var maxY = first.y
            for p in points.dropFirst() {
                minX = min(minX, p.x)
                maxX = max(maxX, p.x)
                minY = min(minY, p.y)
                maxY = max(maxY, p.y)
            }
            return CanvasRect(x: minX, y: minY, width: maxX - minX, height: maxY - minY)
                .expanded(by: max(lineWidth * 0.5, 4))
        case let .line(start, end, _, lineWidth, hasArrow):
            let pad = max(lineWidth, hasArrow ? 12 : 4)
            return CanvasRect(from: start, to: end).expanded(by: pad)
        case let .rectangle(rect, _, lineWidth, _, _):
            return rect.expanded(by: max(lineWidth * 0.5, 4))
        case let .ellipse(rect, _, lineWidth, _):
            return rect.expanded(by: max(lineWidth * 0.5, 4))
        case let .text(origin, text, fontSize, _, hasBackground):
            let lines = text.split(separator: "\n", omittingEmptySubsequences: false)
            let longest = max(lines.map(\.count).max() ?? 1, 2)
            let width = Double(longest) * fontSize * 0.62 + (hasBackground ? 20 : 8)
            let height = Double(max(lines.count, 1)) * fontSize * 1.35 + (hasBackground ? 14 : 6)
            return CanvasRect(x: origin.x, y: origin.y, width: width, height: height)
        }
    }

    public func hitTest(point: CanvasPoint, tolerance: Double = 8.0) -> Bool {
        switch payload {
        case let .stroke(points, _, lineWidth, _):
            let threshold = max(lineWidth * 0.6, tolerance)
            guard let first = points.first else { return false }
            if points.count == 1 {
                return first.distance(to: point) <= threshold
            }
            for i in 0..<(points.count - 1) {
                if distanceFromPoint(point, toSegmentStart: points[i], end: points[i + 1]) <= threshold {
                    return true
                }
            }
            return false

        case let .line(start, end, _, lineWidth, _):
            let threshold = max(lineWidth * 0.6, tolerance)
            return distanceFromPoint(point, toSegmentStart: start, end: end) <= threshold

        case let .rectangle(rect, _, lineWidth, isFilled, _):
            let expanded = rect.expanded(by: max(lineWidth * 0.5, tolerance))
            if !expanded.contains(point) { return false }
            if isFilled { return true }
            let innerMargin = max(lineWidth * 0.5, tolerance)
            if rect.width > innerMargin * 2 && rect.height > innerMargin * 2 {
                let inner = rect.expanded(by: -innerMargin)
                return !inner.contains(point)
            }
            return true

        case let .ellipse(rect, _, lineWidth, isFilled):
            let rx = max(rect.width / 2.0, 1.0)
            let ry = max(rect.height / 2.0, 1.0)
            let cx = rect.x + rx
            let cy = rect.y + ry
            let pad = max(lineWidth * 0.5, tolerance)
            let nxOuter = (point.x - cx) / (rx + pad)
            let nyOuter = (point.y - cy) / (ry + pad)
            let insideOuter = (nxOuter * nxOuter + nyOuter * nyOuter) <= 1.0
            if !insideOuter { return false }
            if isFilled { return true }
            let irx = rx - pad
            let iry = ry - pad
            if irx > 1 && iry > 1 {
                let nxInner = (point.x - cx) / irx
                let nyInner = (point.y - cy) / iry
                return (nxInner * nxInner + nyInner * nyInner) >= 1.0
            }
            return true

        case .text:
            return boundingBox.expanded(by: tolerance * 0.5).contains(point)
        }
    }

    private func distanceFromPoint(_ p: CanvasPoint, toSegmentStart a: CanvasPoint, end b: CanvasPoint) -> Double {
        let dx = b.x - a.x
        let dy = b.y - a.y
        let lenSq = dx * dx + dy * dy
        if lenSq <= 1e-6 {
            return p.distance(to: a)
        }
        let t = max(0, min(1, ((p.x - a.x) * dx + (p.y - a.y) * dy) / lenSq))
        let proj = CanvasPoint(x: a.x + t * dx, y: a.y + t * dy)
        return p.distance(to: proj)
    }
}
