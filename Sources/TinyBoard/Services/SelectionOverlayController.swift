import AppKit
import Foundation

public enum RegionSelectionResult: Sendable {
    case region(rect: CGRect, screenFrame: CGRect)
    case fullScreen(screenFrame: CGRect)
    case cancelled
}

@MainActor
public final class SelectionOverlayController {
    private var windows: [OverlayPanel] = []
    private var continuation: CheckedContinuation<RegionSelectionResult, Never>?

    public init() {}

    public func selectRegion() async -> RegionSelectionResult {
        dismiss()
        return await withCheckedContinuation { continuation in
            self.continuation = continuation
            for screen in NSScreen.screens {
                let panel = OverlayPanel(screen: screen) { [weak self] result in
                    self?.finish(with: result)
                }
                windows.append(panel)
                panel.makeKeyAndOrderFront(nil)
            }
            NSApp.activate(ignoringOtherApps: true)
        }
    }

    private func finish(with result: RegionSelectionResult) {
        let cont = continuation
        continuation = nil
        dismiss()
        cont?.resume(returning: result)
    }

    public func dismiss() {
        for window in windows {
            window.orderOut(nil)
            window.close()
        }
        windows.removeAll()
    }
}

private final class OverlayPanel: NSPanel {
    private let screenFrameValue: CGRect
    private let onComplete: (RegionSelectionResult) -> Void

    init(screen: NSScreen, onComplete: @escaping (RegionSelectionResult) -> Void) {
        self.screenFrameValue = screen.frame
        self.onComplete = onComplete
        super.init(
            contentRect: screen.frame,
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        level = .screenSaver
        isOpaque = false
        backgroundColor = .clear
        hasShadow = false
        ignoresMouseEvents = false
        acceptsMouseMovedEvents = true
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary]

        let view = SelectionCanvasView(frame: CGRect(origin: .zero, size: screen.frame.size)) { [weak self] localRect in
            guard let self else { return }
            let globalRect = CGRect(
                x: self.screenFrameValue.origin.x + localRect.origin.x,
                y: self.screenFrameValue.origin.y + localRect.origin.y,
                width: localRect.width,
                height: localRect.height
            )
            self.onComplete(.region(rect: globalRect, screenFrame: self.screenFrameValue))
        } onFullScreen: { [weak self] in
            guard let self else { return }
            self.onComplete(.fullScreen(screenFrame: self.screenFrameValue))
        } onCancel: { [weak self] in
            self?.onComplete(.cancelled)
        }

        contentView = view
        makeFirstResponder(view)
    }

    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { true }
}

private final class SelectionCanvasView: NSView {
    private var startPoint: CGPoint?
    private var currentPoint: CGPoint?
    private let onSelect: (CGRect) -> Void
    private let onFullScreen: () -> Void
    private let onCancel: () -> Void

    init(
        frame frameRect: NSRect,
        onSelect: @escaping (CGRect) -> Void,
        onFullScreen: @escaping () -> Void,
        onCancel: @escaping () -> Void
    ) {
        self.onSelect = onSelect
        self.onFullScreen = onFullScreen
        self.onCancel = onCancel
        super.init(frame: frameRect)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override var acceptsFirstResponder: Bool { true }

    override func resetCursorRects() {
        addCursorRect(bounds, cursor: .crosshair)
    }

    override func draw(_ dirtyRect: NSRect) {
        guard let ctx = NSGraphicsContext.current?.cgContext else { return }

        ctx.setFillColor(NSColor.black.withAlphaComponent(0.32).cgColor)
        ctx.fill(bounds)

        if let rect = selectionRect(), rect.width > 1, rect.height > 1 {
            ctx.clear(rect)
            ctx.setStrokeColor(NSColor.systemBlue.cgColor)
            ctx.setLineWidth(2.0)
            ctx.stroke(rect)

            let label = "\(Int(rect.width.rounded())) × \(Int(rect.height.rounded())) px"
            let attrs: [NSAttributedString.Key: Any] = [
                .font: NSFont.monospacedSystemFont(ofSize: 12, weight: .semibold),
                .foregroundColor: NSColor.white
            ]
            let size = (label as NSString).size(withAttributes: attrs)
            let badgeRect = CGRect(
                x: min(max(rect.midX - (size.width + 14) / 2, 8), bounds.width - size.width - 22),
                y: rect.maxY + 8 + size.height + 8 < bounds.height ? rect.maxY + 8 : max(rect.minY - size.height - 16, 8),
                width: size.width + 14,
                height: size.height + 8
            )
            let path = CGPath(roundedRect: badgeRect, cornerWidth: 6, cornerHeight: 6, transform: nil)
            ctx.setFillColor(NSColor.black.withAlphaComponent(0.78).cgColor)
            ctx.addPath(path)
            ctx.fillPath()
            (label as NSString).draw(at: CGPoint(x: badgeRect.minX + 7, y: badgeRect.minY + 4), withAttributes: attrs)
        } else {
            let hint = "Drag to select region  •  Space/Enter for full screen  •  Esc to cancel"
            let attrs: [NSAttributedString.Key: Any] = [
                .font: NSFont.systemFont(ofSize: 14, weight: .medium),
                .foregroundColor: NSColor.white
            ]
            let size = (hint as NSString).size(withAttributes: attrs)
            let pill = CGRect(
                x: bounds.midX - (size.width + 28) / 2,
                y: bounds.height - 84,
                width: size.width + 28,
                height: size.height + 16
            )
            let path = CGPath(roundedRect: pill, cornerWidth: 10, cornerHeight: 10, transform: nil)
            ctx.setFillColor(NSColor.black.withAlphaComponent(0.72).cgColor)
            ctx.addPath(path)
            ctx.fillPath()
            (hint as NSString).draw(at: CGPoint(x: pill.minX + 14, y: pill.minY + 8), withAttributes: attrs)
        }
    }

    override func mouseDown(with event: NSEvent) {
        let p = convert(event.locationInWindow, from: nil)
        startPoint = p
        currentPoint = p
        needsDisplay = true
    }

    override func mouseDragged(with event: NSEvent) {
        currentPoint = convert(event.locationInWindow, from: nil)
        needsDisplay = true
    }

    override func mouseUp(with event: NSEvent) {
        currentPoint = convert(event.locationInWindow, from: nil)
        if let rect = selectionRect(), rect.width >= 6, rect.height >= 6 {
            onSelect(rect)
        } else {
            startPoint = nil
            currentPoint = nil
            needsDisplay = true
        }
    }

    override func keyDown(with event: NSEvent) {
        switch event.keyCode {
        case 53: // Escape
            onCancel()
        case 36, 49: // Return, Space
            onFullScreen()
        default:
            super.keyDown(with: event)
        }
    }

    private func selectionRect() -> CGRect? {
        guard let start = startPoint, let current = currentPoint else { return nil }
        return CGRect(
            x: min(start.x, current.x),
            y: min(start.y, current.y),
            width: abs(current.x - start.x),
            height: abs(current.y - start.y)
        )
    }
}
