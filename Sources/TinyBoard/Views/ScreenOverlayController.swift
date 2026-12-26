import AppKit
import SwiftUI

@MainActor
public final class ScreenOverlayController {
    private let controller: AppController
    private var canvasPanel: TransparentOverlayPanel?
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
        let canvasHost = NSHostingController(rootView: TransparentDrawingSurface(document: doc))
        canvasHost.view.wantsLayer = true
        canvasHost.view.layer?.backgroundColor = .clear
        canvas.contentViewController = canvasHost
        canvasPanel = canvas

        let toolbarView = OverlayToolbarView(
            document: doc,
            controller: controller,
            isClickThrough: Binding(
                get: { [weak self] in self?.isClickThrough ?? false },
                set: { [weak self] newValue in self?.setClickThrough(newValue) }
            ),
            currentDisplayID: MonitorService.displayID(for: screen),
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

        let toolbarSize = NSSize(width: 820, height: 56)
        let toolbarOrigin = NSPoint(
            x: screen.frame.midX - toolbarSize.width / 2,
            y: screen.frame.maxY - toolbarSize.height - 46
        )
        let toolbar = FloatingToolbarPanel(frame: NSRect(origin: toolbarOrigin, size: toolbarSize))
        toolbar.contentViewController = toolbarHost
        toolbarPanel = toolbar

        canvas.orderFrontRegardless()
        toolbar.orderFrontRegardless()
        canvas.makeKey()
        NSApp.activate(ignoringOtherApps: true)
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
            }
        }
    }

    public func setClickThrough(_ enabled: Bool) {
        isClickThrough = enabled
        canvasPanel?.ignoresMouseEvents = enabled
        if enabled {
            toolbarPanel?.orderFrontRegardless()
        } else {
            canvasPanel?.makeKeyAndOrderFront(nil)
            toolbarPanel?.orderFrontRegardless()
        }
    }

    public func close() {
        removeKeyMonitor()
        canvasPanel?.orderOut(nil)
        canvasPanel?.close()
        canvasPanel = nil
        toolbarPanel?.orderOut(nil)
        toolbarPanel?.close()
        toolbarPanel = nil
        currentScreen = nil
        document = nil
        isClickThrough = false
    }

    private func captureAndSave(copyOnly: Bool) async {
        guard let screen = currentScreen, let doc = document else { return }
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

            if event.keyCode == 53 && !isTyping { // Escape closes overlay
                self.close()
                return nil
            }

            if flags.contains(.command) {
                guard let chars = event.charactersIgnoringModifiers?.lowercased() else { return event }
                switch chars {
                case "z":
                    if flags.contains(.shift) { doc.redo() } else { doc.undo() }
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

            if let chars = event.charactersIgnoringModifiers, let first = chars.first,
               !flags.contains(.control), !flags.contains(.option),
               let tool = DrawingTool.from(keyCharacter: first) {
                doc.selectedTool = tool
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

private struct TransparentDrawingSurface: View {
    @Bindable var document: AnnotationDocument

    @State private var draftItem: AnnotationItem?
    @State private var dragStart: CanvasPoint?
    @State private var lastDragLocation: CanvasPoint?
    @State private var didRecordEraseUndo = false
    @FocusState private var focusedTextID: UUID?

    var body: some View {
        ZStack(alignment: .topLeading) {
            // Very subtle tint keeps cursor tracking reliable across transparent pixels.
            Color.black.opacity(0.004)

            Canvas { context, _ in
                context.withCGContext { cgCtx in
                    cgCtx.setLineCap(.round)
                    cgCtx.setLineJoin(.round)
                    for item in document.items {
                        if item.id == document.editingTextItemID { continue }
                        ImageExportService.draw(item: item, in: cgCtx)
                    }
                    if let draft = draftItem {
                        ImageExportService.draw(item: draft, in: cgCtx)
                    }
                    if let selectedID = document.selectedItemID,
                       let selected = document.items.first(where: { $0.id == selectedID }) {
                        let box = selected.boundingBox.expanded(by: 4).cgRect
                        cgCtx.setStrokeColor(RGBAColor.blue.cgColor)
                        cgCtx.setLineWidth(1.5)
                        cgCtx.setLineDash(phase: 0, lengths: [6, 4])
                        cgCtx.stroke(box)
                    }
                }
            }
            .contentShape(Rectangle())
            .gesture(drawingGesture())

            if let editingID = document.editingTextItemID,
               let item = document.items.first(where: { $0.id == editingID }),
               case let .text(origin, text, fontSize, color, hasBackground) = item.payload {
                TextField("Type text...", text: Binding(
                    get: {
                        if let current = document.items.first(where: { $0.id == editingID }),
                           case let .text(_, value, _, _, _) = current.payload {
                            return value
                        }
                        return text
                    },
                    set: { newValue in
                        document.updateText(id: editingID, newText: newValue, removeIfEmpty: false)
                    }
                ), axis: .vertical)
                .textFieldStyle(.plain)
                .font(.system(size: max(fontSize, 12), weight: .medium))
                .foregroundStyle(Color(red: color.red, green: color.green, blue: color.blue))
                .padding(.horizontal, hasBackground ? 10 : 4)
                .padding(.vertical, hasBackground ? 7 : 3)
                .frame(minWidth: 120, alignment: .leading)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(hasBackground ? Color.white.opacity(0.92) : Color.clear)
                        .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.accentColor, lineWidth: 1.5))
                )
                .focused($focusedTextID, equals: editingID)
                .offset(x: origin.x, y: origin.y)
                .onAppear { focusedTextID = editingID }
                .onSubmit {
                    document.updateText(id: editingID, newText: text, removeIfEmpty: true)
                    document.editingTextItemID = nil
                }
            }
        }
        .ignoresSafeArea()
    }

    private func drawingGesture() -> some Gesture {
        DragGesture(minimumDistance: 0)
            .onChanged { value in
                let isShift = NSEvent.modifierFlags.contains(.shift)
                let start = CanvasPoint(value.startLocation)
                let current = CanvasPoint(value.location)

                if document.editingTextItemID != nil {
                    document.editingTextItemID = nil
                    return
                }

                switch document.selectedTool {
                case .select:
                    if dragStart == nil {
                        dragStart = start
                        lastDragLocation = start
                        document.selectedItemID = document.topItemID(at: start)
                        if document.selectedItemID != nil {
                            document.pushUndoSnapshot()
                        }
                    } else if let selectedID = document.selectedItemID, let last = lastDragLocation {
                        document.moveItem(id: selectedID, dx: current.x - last.x, dy: current.y - last.y)
                        lastDragLocation = current
                    }

                case .pen, .highlighter:
                    let isHighlighter = document.selectedTool == .highlighter
                    if var draft = draftItem,
                       case let .stroke(points, color, width, hl) = draft.payload {
                        if let last = points.last, last.distance(to: current) >= 1.5 {
                            var updated = points
                            updated.append(current)
                            draft.payload = .stroke(points: updated, color: color, lineWidth: width, isHighlighter: hl)
                            draftItem = draft
                        }
                    } else {
                        draftItem = AnnotationItem(
                            payload: .stroke(
                                points: [start, current],
                                color: document.strokeColor,
                                lineWidth: document.lineWidth,
                                isHighlighter: isHighlighter
                            )
                        )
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

                case .ellipse:
                    draftItem = AnnotationItem(
                        payload: .ellipse(
                            rect: CanvasRect(from: start, to: current, squareLocked: isShift),
                            color: document.strokeColor,
                            lineWidth: document.lineWidth,
                            isFilled: document.fillShapes
                        )
                    )

                case .eraser:
                    if document.erase(at: current, tolerance: max(document.lineWidth * 1.6, 12), recordUndo: !didRecordEraseUndo) {
                        didRecordEraseUndo = true
                    }

                case .text:
                    break
                }
            }
            .onEnded { value in
                let start = CanvasPoint(value.startLocation)
                if document.selectedTool == .text, document.editingTextItemID == nil {
                    let item = AnnotationItem(
                        payload: .text(
                            origin: start,
                            text: "",
                            fontSize: document.fontSize,
                            color: document.strokeColor,
                            hasBackground: document.textHasBackground
                        )
                    )
                    document.addItem(item, recordUndo: true)
                    document.selectedItemID = item.id
                    document.editingTextItemID = item.id
                } else if let draft = draftItem {
                    document.addItem(draft, recordUndo: true)
                    draftItem = nil
                }
                dragStart = nil
                lastDragLocation = nil
                didRecordEraseUndo = false
            }
    }
}

private struct OverlayToolbarView: View {
    @Bindable var document: AnnotationDocument
    let controller: AppController
    @Binding var isClickThrough: Bool
    let currentDisplayID: UInt32?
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

            Button { document.undo() } label: { Image(systemName: "arrow.uturn.backward") }
                .disabled(!document.canUndo)
                .buttonStyle(.plain)
                .help("Undo (⌘Z)")

            Button { document.redo() } label: { Image(systemName: "arrow.uturn.forward") }
                .disabled(!document.canRedo)
                .buttonStyle(.plain)
                .help("Redo (⇧⌘Z)")

            Button { document.clearAnnotations() } label: { Image(systemName: "trash") }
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
            .help(isClickThrough ? "Resume Drawing" : "Click-Through Mode")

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
}
