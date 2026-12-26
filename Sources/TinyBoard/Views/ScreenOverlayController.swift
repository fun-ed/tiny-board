import AppKit
import SwiftUI

@MainActor
public final class ScreenOverlayController {
    private let controller: AppController
    private var canvasPanel: TransparentOverlayPanel?
    private var canvasView: TransparentOverlayCanvasView?
    private var toolbarPanel: FloatingToolbarPanel?
    private var currentScreen: NSScreen?
    private var document: AnnotationDocument?
    private var keyMonitor: Any?
    private var isClickThrough: Bool = false

    public var isVisible: Bool { canvasPanel != nil }

    public init(controller: AppController) {
        self.controller = controller
    }

    public func toggle(on screen: NSScreen? = nil) {
        if isVisible {
            close()
        } else {
            show(on: screen ?? controller.targetScreen())
        }
    }

    public func show(on screen: NSScreen?) {
        guard let screen else { return }
        close()
        currentScreen = screen
        isClickThrough = false

        let doc = AnnotationDocument(
            baseImage: nil,
            canvasSize: screen.frame.size,
            background: .white
        )
        doc.selectedTool = .pen
        document = doc

        let canvas = TransparentOverlayPanel(frame: screen.frame)
        let view = TransparentOverlayCanvasView(
            frame: CGRect(origin: .zero, size: screen.frame.size),
            document: doc
        )
        canvas.contentView = view
        canvasPanel = canvas
        canvasView = view

        let toolbarView = OverlayToolbarView(
            document: doc,
            controller: controller,
            isClickThrough: Binding(
                get: { [weak self] in self?.isClickThrough ?? false },
                set: { [weak self] newValue in self?.setClickThrough(newValue) }
            ),
            currentDisplayID: MonitorService.displayID(for: screen),
            onDocumentChanged: { [weak self] in
                self?.canvasView?.needsDisplay = true
            },
            onSwitchMonitor: { [weak self] displayID in
                self?.moveToMonitor(displayID: displayID)
            },
            onSave: { [weak self] in
                Task { await self?.captureAndSave(copyOnly: false) }
            },
            onCopy: { [weak self] in
                Task { await self?.captureAndSave(copyOnly: true) }
            },
            onClose: { [weak self] in
                self?.close()
            }
        )
        let toolbarHost = NSHostingController(rootView: toolbarView)
        toolbarHost.view.wantsLayer = true
        toolbarHost.view.layer?.backgroundColor = .clear

        let toolbarSize = NSSize(width: 820, height: 58)
        let toolbarOrigin = NSPoint(
            x: screen.frame.midX - toolbarSize.width / 2,
            y: screen.frame.maxY - toolbarSize.height - 50
        )
        let toolbar = FloatingToolbarPanel(frame: NSRect(origin: toolbarOrigin, size: toolbarSize))
        toolbar.contentViewController = toolbarHost
        toolbarPanel = toolbar

        canvas.orderFrontRegardless()
        toolbar.orderFrontRegardless()
        NSApp.activate(ignoringOtherApps: true)
        canvas.makeKey()
        canvas.makeFirstResponder(view)
        view.needsDisplay = true
        installKeyMonitor()
    }

    public func moveToMonitor(displayID: UInt32) {
        controller.settingsStore.settings.targetDisplayID = displayID
        if let screen = MonitorService.resolveScreen(preferredDisplayID: displayID) {
            let existingItems = document?.items ?? []
            show(on: screen)
            if let doc = document {
                for item in existingItems {
                    doc.addItem(item, recordUndo: false)
                }
                canvasView?.needsDisplay = true
            }
        }
    }

    public func toggleClickThrough() {
        guard isVisible else { return }
        setClickThrough(!isClickThrough)
    }

    public func setClickThrough(_ enabled: Bool) {
        isClickThrough = enabled
        canvasPanel?.ignoresMouseEvents = enabled
        canvasView?.isDrawingEnabled = !enabled
        canvasView?.needsDisplay = true
        if enabled {
            toolbarPanel?.orderFrontRegardless()
        } else {
            canvasPanel?.makeKeyAndOrderFront(nil)
            if let view = canvasView {
                canvasPanel?.makeFirstResponder(view)
            }
            toolbarPanel?.orderFrontRegardless()
        }
    }

    public func close() {
        removeKeyMonitor()
        canvasView?.commitActiveTextEditor()
        canvasPanel?.orderOut(nil)
        canvasPanel?.close()
        canvasPanel = nil
        canvasView = nil
        toolbarPanel?.orderOut(nil)
        toolbarPanel?.close()
        toolbarPanel = nil
        currentScreen = nil
        document = nil
        isClickThrough = false
    }

    private func captureAndSave(copyOnly: Bool) async {
        guard let screen = currentScreen, let doc = document else { return }
        canvasView?.commitActiveTextEditor()
        guard ScreenCaptureService.hasPermission() else {
            _ = ScreenCaptureService.requestPermission()
            return
        }

        // Hide overlay panels momentarily so we capture the clean screen underneath.
        canvasPanel?.orderOut(nil)
        toolbarPanel?.orderOut(nil)
        try? await Task.sleep(for: .milliseconds(90))

        do {
            let baseImage = try await ScreenCaptureService.captureFullScreen(screen: screen)
            let scale = screen.backingScaleFactor
            let composite = try ImageExportService.renderComposite(
                baseImage: baseImage,
                canvasSize: screen.frame.size,
                background: .image,
                items: doc.items,
                scale: scale
            )

            if copyOnly {
                ImageExportService.copyToClipboard(image: composite)
                controller.lastStatusMessage = "Copied overlay screenshot"
            } else {
                let format = controller.settingsStore.settings.exportFormat
                let dir = try controller.settingsStore.ensureSaveDirectory()
                let url = dir.appendingPathComponent(ImageExportService.timestampedFilename(format: format))
                try ImageExportService.save(
                    image: composite,
                    to: url,
                    format: format,
                    jpegQuality: controller.settingsStore.settings.jpegQuality
                )
                if controller.settingsStore.settings.autoCopyOnSave {
                    ImageExportService.copyToClipboard(image: composite)
                }
                controller.settingsStore.recordSavedFile(url)
                controller.lastStatusMessage = "Saved \(url.lastPathComponent)"
            }
        } catch {
            controller.lastErrorMessage = error.localizedDescription
        }

        // Restore overlay after capture.
        canvasPanel?.orderFrontRegardless()
        toolbarPanel?.orderFrontRegardless()
    }

    private func installKeyMonitor() {
        removeKeyMonitor()
        keyMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            guard let self, let doc = self.document else { return event }
            let isTyping = doc.editingTextItemID != nil || (NSApp.keyWindow?.firstResponder is NSTextView)
            let flags = event.modifierFlags.intersection(.deviceIndependentFlagsMask)

            if event.keyCode == 48 && !isTyping { // Tab toggles Click-Through mode
                self.toggleClickThrough()
                return nil
            }

            if event.keyCode == 53 && !isTyping { // Escape closes overlay
                self.close()
                return nil
            }

            if flags.contains(.command) {
                guard let chars = event.charactersIgnoringModifiers?.lowercased() else { return event }
                switch chars {
                case "z":
                    if flags.contains(.shift) { doc.redo() } else { doc.undo() }
                    self.canvasView?.needsDisplay = true
                    return nil
                case "s":
                    Task { await self.captureAndSave(copyOnly: false) }
                    return nil
                case "c" where !isTyping:
                    Task { await self.captureAndSave(copyOnly: true) }
                    return nil
                default:
                    return event
                }
            }

            if isTyping { return event }

            if event.keyCode == 51 || event.keyCode == 117 {
                if let selectedID = doc.selectedItemID {
                    doc.removeItem(id: selectedID)
                    self.canvasView?.needsDisplay = true
                    return nil
                }
            }

            if let chars = event.charactersIgnoringModifiers, let first = chars.first,
               !flags.contains(.control), !flags.contains(.option),
               let tool = DrawingTool.from(keyCharacter: first) {
                self.setClickThrough(false)
                doc.selectedTool = tool
                self.canvasView?.needsDisplay = true
                return nil
            }

            return event
        }
    }

    private func removeKeyMonitor() {
        if let keyMonitor {
            NSEvent.removeMonitor(keyMonitor)
            self.keyMonitor = nil
        }
    }
}

private final class TransparentOverlayPanel: NSPanel {
    init(frame: CGRect) {
        super.init(
            contentRect: frame,
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        level = .floating
        isOpaque = false
        backgroundColor = .clear
        hasShadow = false
        ignoresMouseEvents = false
        acceptsMouseMovedEvents = true
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary]
    }

    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { false }
}

private final class FloatingToolbarPanel: NSPanel {
    init(frame: CGRect) {
        super.init(
            contentRect: frame,
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        level = .statusBar
        isOpaque = false
        backgroundColor = .clear
        hasShadow = false
        isMovableByWindowBackground = true
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary]
    }

    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { false }
}

@MainActor
private final class TransparentOverlayCanvasView: NSView, NSTextFieldDelegate {
    private let document: AnnotationDocument
    private var draftItem: AnnotationItem?
    private var dragStart: CanvasPoint?
    private var lastDragLocation: CanvasPoint?
    private var didRecordEraseUndo = false
    private var activeTextField: NSTextField?
    private var activeTextItemID: UUID?

    var isDrawingEnabled: Bool = true

    init(frame frameRect: NSRect, document: AnnotationDocument) {
        self.document = document
        super.init(frame: frameRect)
        wantsLayer = true
        layer?.backgroundColor = NSColor.clear.cgColor
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // Use top-left origin so coordinates match ImageExportService directly.
    override var isFlipped: Bool { true }
    override var acceptsFirstResponder: Bool { true }

    override func acceptsFirstMouse(for event: NSEvent?) -> Bool {
        isDrawingEnabled
    }

    override func hitTest(_ point: NSPoint) -> NSView? {
        guard isDrawingEnabled else { return nil }
        if let tf = activeTextField, tf.frame.contains(point) {
            return tf
        }
        return bounds.contains(point) ? self : nil
    }

    override func resetCursorRects() {
        if isDrawingEnabled {
            addCursorRect(bounds, cursor: .crosshair)
        }
    }

    override func draw(_ dirtyRect: NSRect) {
        guard let ctx = NSGraphicsContext.current?.cgContext else { return }

        // Keep alpha >= 0.02 so WindowServer reliably routes pointer events to this overlay.
        if isDrawingEnabled {
            ctx.setFillColor(NSColor(white: 0.0, alpha: 0.02).cgColor)
            ctx.fill(bounds)

            ctx.saveGState()
            ctx.setStrokeColor(NSColor.systemBlue.withAlphaComponent(0.65).cgColor)
            ctx.setLineWidth(4.0)
            ctx.stroke(bounds.insetBy(dx: 2, dy: 2))
            ctx.restoreGState()
        }

        ctx.setLineCap(.round)
        ctx.setLineJoin(.round)

        for item in document.items {
            if item.id == activeTextItemID { continue }
            ImageExportService.draw(item: item, in: ctx)
        }
        if let draft = draftItem {
            ImageExportService.draw(item: draft, in: ctx)
        }
        if let selectedID = document.selectedItemID,
           let selected = document.items.first(where: { $0.id == selectedID }) {
            let box = selected.boundingBox.expanded(by: 4).cgRect
            ctx.saveGState()
            ctx.setStrokeColor(RGBAColor.blue.cgColor)
            ctx.setLineWidth(1.5)
            ctx.setLineDash(phase: 0, lengths: [6, 4])
            ctx.stroke(box)
            ctx.restoreGState()
        }
    }

    override func mouseDown(with event: NSEvent) {
        guard isDrawingEnabled else { return }
        if activeTextField != nil {
            commitActiveTextEditor()
            return
        }

        let point = CanvasPoint(convert(event.locationInWindow, from: nil))
        dragStart = point
        lastDragLocation = point
        didRecordEraseUndo = false

        switch document.selectedTool {
        case .select:
            document.selectedItemID = document.topItemID(at: point)
            if document.selectedItemID != nil {
                document.pushUndoSnapshot()
            }
            needsDisplay = true

        case .pen, .highlighter:
            draftItem = AnnotationItem(
                payload: .stroke(
                    points: [point],
                    color: document.strokeColor,
                    lineWidth: document.lineWidth,
                    isHighlighter: document.selectedTool == .highlighter
                )
            )
            needsDisplay = true

        case .line, .arrow:
            draftItem = AnnotationItem(
                payload: .line(
                    start: point,
                    end: point,
                    color: document.strokeColor,
                    lineWidth: document.lineWidth,
                    hasArrow: document.selectedTool == .arrow
                )
            )
            needsDisplay = true

        case .rectangle:
            draftItem = AnnotationItem(
                payload: .rectangle(
                    rect: CanvasRect(from: point, to: point),
                    color: document.strokeColor,
                    lineWidth: document.lineWidth,
                    isFilled: document.fillShapes,
                    cornerRadius: 4
                )
            )
            needsDisplay = true

        case .ellipse:
            draftItem = AnnotationItem(
                payload: .ellipse(
                    rect: CanvasRect(from: point, to: point),
                    color: document.strokeColor,
                    lineWidth: document.lineWidth,
                    isFilled: document.fillShapes
                )
            )
            needsDisplay = true

        case .eraser:
            if document.erase(at: point, tolerance: max(document.lineWidth * 1.6, 14), recordUndo: true) {
                didRecordEraseUndo = true
                needsDisplay = true
            }

        case .text:
            beginTextEditor(at: point)
        }
    }

    override func mouseDragged(with event: NSEvent) {
        guard isDrawingEnabled, let start = dragStart else { return }
        let current = CanvasPoint(convert(event.locationInWindow, from: nil))
        let isShift = event.modifierFlags.contains(.shift)

        switch document.selectedTool {
        case .select:
            if let selectedID = document.selectedItemID, let last = lastDragLocation {
                document.moveItem(id: selectedID, dx: current.x - last.x, dy: current.y - last.y)
                lastDragLocation = current
                needsDisplay = true
            }

        case .pen, .highlighter:
            if var draft = draftItem,
               case let .stroke(points, color, width, hl) = draft.payload {
                if let last = points.last, last.distance(to: current) >= 1.5 {
                    var updated = points
                    updated.append(current)
                    draft.payload = .stroke(points: updated, color: color, lineWidth: width, isHighlighter: hl)
                    draftItem = draft
                    needsDisplay = true
                }
            }

        case .line, .arrow:
            draftItem = AnnotationItem(
                payload: .line(
                    start: start,
                    end: current,
                    color: document.strokeColor,
                    lineWidth: document.lineWidth,
                    hasArrow: document.selectedTool == .arrow
                )
            )
            needsDisplay = true

        case .rectangle:
            draftItem = AnnotationItem(
                payload: .rectangle(
                    rect: CanvasRect(from: start, to: current, squareLocked: isShift),
                    color: document.strokeColor,
                    lineWidth: document.lineWidth,
                    isFilled: document.fillShapes,
                    cornerRadius: 4
                )
            )
            needsDisplay = true

        case .ellipse:
            draftItem = AnnotationItem(
                payload: .ellipse(
                    rect: CanvasRect(from: start, to: current, squareLocked: isShift),
                    color: document.strokeColor,
                    lineWidth: document.lineWidth,
                    isFilled: document.fillShapes
                )
            )
            needsDisplay = true

        case .eraser:
            if document.erase(at: current, tolerance: max(document.lineWidth * 1.6, 14), recordUndo: !didRecordEraseUndo) {
                didRecordEraseUndo = true
                needsDisplay = true
            }

        case .text:
            break
        }
    }

    override func mouseUp(with event: NSEvent) {
        guard isDrawingEnabled else { return }
        if let draft = draftItem {
            document.addItem(draft, recordUndo: true)
            draftItem = nil
            needsDisplay = true
        }
        dragStart = nil
        lastDragLocation = nil
        didRecordEraseUndo = false
    }

    private func beginTextEditor(at point: CanvasPoint) {
        let item = AnnotationItem(
            payload: .text(
                origin: point,
                text: "",
                fontSize: document.fontSize,
                color: document.strokeColor,
                hasBackground: document.textHasBackground
            )
        )
        document.addItem(item, recordUndo: true)
        document.selectedItemID = item.id
        document.editingTextItemID = item.id
        activeTextItemID = item.id

        let tf = NSTextField(frame: NSRect(x: point.x, y: point.y, width: 220, height: max(document.fontSize * 1.8, 34)))
        tf.font = NSFont.systemFont(ofSize: CGFloat(document.fontSize), weight: .medium)
        tf.textColor = NSColor(srgbRed: document.strokeColor.red, green: document.strokeColor.green, blue: document.strokeColor.blue, alpha: 1.0)
        tf.backgroundColor = document.textHasBackground ? NSColor.white.withAlphaComponent(0.92) : .clear
        tf.isBordered = true
        tf.focusRingType = .default
        tf.placeholderString = "Type text..."
        tf.delegate = self
        addSubview(tf)
        window?.makeFirstResponder(tf)
        activeTextField = tf
        needsDisplay = true
    }

    func commitActiveTextEditor() {
        guard let tf = activeTextField, let id = activeTextItemID else { return }
        let value = tf.stringValue
        tf.removeFromSuperview()
        activeTextField = nil
        activeTextItemID = nil
        document.editingTextItemID = nil
        document.updateText(id: id, newText: value, removeIfEmpty: true)
        needsDisplay = true
    }

    func controlTextDidEndEditing(_ obj: Notification) {
        commitActiveTextEditor()
    }
}

private struct OverlayToolbarView: View {
    @Bindable var document: AnnotationDocument
    let controller: AppController
    @Binding var isClickThrough: Bool
    let currentDisplayID: UInt32?
    let onDocumentChanged: () -> Void
    let onSwitchMonitor: (UInt32) -> Void
    let onSave: () -> Void
    let onCopy: () -> Void
    let onClose: () -> Void

    var body: some View {
        HStack(spacing: 6) {
            ForEach(DrawingTool.allCases) { tool in
                Button {
                    isClickThrough = false
                    document.selectedTool = tool
                    onDocumentChanged()
                } label: {
                    Image(systemName: tool.systemImage)
                        .font(.system(size: 13, weight: .semibold))
                        .frame(width: 28, height: 28)
                        .background(
                            RoundedRectangle(cornerRadius: 6)
                                .fill(!isClickThrough && document.selectedTool == tool ? Color.accentColor.opacity(0.28) : Color.clear)
                        )
                }
                .buttonStyle(.plain)
                .help("\(tool.label) (\(tool.shortcutKey))")
            }

            Divider().frame(height: 20)

            ForEach([RGBAColor.red, .yellow, .green, .blue, .white, .black], id: \.self) { color in
                Circle()
                    .fill(Color(red: color.red, green: color.green, blue: color.blue))
                    .frame(width: 15, height: 15)
                    .overlay(
                        Circle().stroke(Color.primary.opacity(document.strokeColor == color ? 0.95 : 0.25), lineWidth: document.strokeColor == color ? 2 : 1)
                    )
                    .onTapGesture {
                        document.strokeColor = color
                    }
            }

            Divider().frame(height: 20)

            Button {
                document.undo()
                onDocumentChanged()
            } label: {
                Image(systemName: "arrow.uturn.backward")
            }
            .disabled(!document.canUndo)
            .buttonStyle(.plain)
            .help("Undo (⌘Z)")

            Button {
                document.redo()
                onDocumentChanged()
            } label: {
                Image(systemName: "arrow.uturn.forward")
            }
            .disabled(!document.canRedo)
            .buttonStyle(.plain)
            .help("Redo (⇧⌘Z)")

            Button {
                document.clearAnnotations()
                onDocumentChanged()
            } label: {
                Image(systemName: "trash")
            }
            .disabled(document.items.isEmpty)
            .buttonStyle(.plain)
            .help("Clear")

            if controller.monitors.count > 1 {
                Divider().frame(height: 20)
                Menu {
                    ForEach(controller.monitors) { monitor in
                        Button {
                            onSwitchMonitor(monitor.displayID)
                        } label: {
                            if monitor.displayID == currentDisplayID {
                                Label(monitor.displayLabel, systemImage: "checkmark")
                            } else {
                                Text(monitor.displayLabel)
                            }
                        }
                    }
                } label: {
                    Image(systemName: "display.2")
                }
                .menuStyle(.borderlessButton)
                .frame(width: 26)
                .help("Switch Monitor")
            }

            Divider().frame(height: 20)

            Button {
                isClickThrough.toggle()
            } label: {
                Image(systemName: isClickThrough ? "hand.tap.fill" : "hand.tap")
                    .foregroundStyle(isClickThrough ? .orange : .primary)
            }
            .buttonStyle(.plain)
            .help(clickThroughTooltip)

            Button(action: onCopy) {
                Image(systemName: "doc.on.doc")
            }
            .buttonStyle(.plain)
            .help("Copy Screenshot (⌘C)")

            Button(action: onSave) {
                Image(systemName: "square.and.arrow.down")
            }
            .buttonStyle(.plain)
            .help("Save Screenshot (⌘S)")

            Button(action: onClose) {
                Image(systemName: "xmark.circle.fill")
                    .foregroundStyle(.secondary)
            }
            .buttonStyle(.plain)
            .help("Close Overlay (Esc)")
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(.ultraThinMaterial, in: Capsule())
        .overlay(
            Capsule().stroke(Color.primary.opacity(0.14), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.28), radius: 12, x: 0, y: 4)
    }

    private var clickThroughTooltip: String {
        let key = controller.settingsStore.settings.combo(for: .toggleOverlayClickThrough)?.displayString ?? "⌃⇧X"
        return isClickThrough ? "Resume Drawing (\(key))" : "Click-Through Mode (\(key) / Tab)"
    }
}
