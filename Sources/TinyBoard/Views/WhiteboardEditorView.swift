import AppKit
import SwiftUI

struct WhiteboardEditorView: View {
    @Bindable var document: AnnotationDocument
    let controller: AppController

    @State private var customColor: Color = .red
    @State private var toastMessage: String?
    @State private var keyMonitor: Any?

    var body: some View {
        VStack(spacing: 0) {
            topToolbar
            Divider()
            WhiteboardCanvasView(document: document)
                .overlay(alignment: .bottom) {
                    if let toast = toastMessage {
                        Text(toast)
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 7)
                            .background(.black.opacity(0.78), in: Capsule())
                            .padding(.bottom, 16)
                            .transition(.opacity.combined(with: .move(edge: .bottom)))
                    }
                }
            Divider()
            bottomStyleBar
        }
        .frame(minWidth: 820, minHeight: 560)
        .onAppear {
            customColor = Color(
                red: document.strokeColor.red,
                green: document.strokeColor.green,
                blue: document.strokeColor.blue
            )
            installLocalKeyMonitor()
        }
        .onDisappear {
            removeLocalKeyMonitor()
        }
    }

    private var topToolbar: some View {
        HStack(spacing: 6) {
            ForEach(DrawingTool.allCases) { tool in
                Button {
                    document.selectedTool = tool
                } label: {
                    VStack(spacing: 2) {
                        Image(systemName: tool.systemImage)
                            .font(.system(size: 14, weight: .medium))
                        Text(tool.shortcutKey)
                            .font(.system(size: 9, weight: .semibold, design: .monospaced))
                            .foregroundStyle(.secondary)
                    }
                    .frame(width: 36, height: 38)
                    .background(
                        RoundedRectangle(cornerRadius: 7)
                            .fill(document.selectedTool == tool ? Color.accentColor.opacity(0.18) : Color.clear)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 7)
                            .stroke(document.selectedTool == tool ? Color.accentColor : Color.clear, lineWidth: 1.2)
                    )
                }
                .buttonStyle(.plain)
                .help("\(tool.label) (\(tool.shortcutKey))")
            }

            Divider().frame(height: 24).padding(.horizontal, 4)

            Button {
                document.undo()
            } label: {
                Image(systemName: "arrow.uturn.backward")
            }
            .disabled(!document.canUndo)
            .help("Undo (⌘Z)")

            Button {
                document.redo()
            } label: {
                Image(systemName: "arrow.uturn.forward")
            }
            .disabled(!document.canRedo)
            .help("Redo (⇧⌘Z)")

            Button {
                document.clearAnnotations()
            } label: {
                Image(systemName: "trash")
            }
            .disabled(document.items.isEmpty)
            .help("Clear all annotations")

            Spacer()

            Button {
                controller.copyDocument(document)
                showToast("Copied to clipboard")
            } label: {
                Label("Copy", systemImage: "doc.on.doc")
            }
            .help("Copy image (⌘C)")

            Button {
                if let url = controller.saveDocument(document, askLocation: true) {
                    showToast("Saved \(url.lastPathComponent)")
                }
            } label: {
                Label("Save As", systemImage: "square.and.arrow.down.on.square")
            }
            .help("Save As (⇧⌘S)")

            Button {
                if let url = controller.saveDocument(document, askLocation: false) {
                    showToast("Saved \(url.lastPathComponent)")
                }
            } label: {
                Label("Save", systemImage: "square.and.arrow.down")
            }
            .buttonStyle(.borderedProminent)
            .help("Quick Save (⌘S)")
        }
        .padding(.horizontal, 14)
        .padding(.top, 16)
        .padding(.bottom, 10)
        .background(Color(nsColor: .windowBackgroundColor))
    }

    private var bottomStyleBar: some View {
        HStack(spacing: 12) {
            HStack(spacing: 5) {
                ForEach(RGBAColor.palette, id: \.self) { color in
                    Circle()
                        .fill(Color(red: color.red, green: color.green, blue: color.blue))
                        .frame(width: 18, height: 18)
                        .overlay(
                            Circle()
                                .stroke(Color.primary.opacity(document.strokeColor == color ? 0.9 : 0.2), lineWidth: document.strokeColor == color ? 2 : 1)
                        )
                        .onTapGesture {
                            document.strokeColor = color
                            customColor = Color(red: color.red, green: color.green, blue: color.blue)
                        }
                }
                ColorPicker("", selection: $customColor, supportsOpacity: false)
                    .labelsHidden()
                    .frame(width: 24)
                    .onChange(of: customColor) { _, newColor in
                        if let nsColor = NSColor(newColor).usingColorSpace(.sRGB) {
                            document.strokeColor = RGBAColor(
                                red: Double(nsColor.redComponent),
                                green: Double(nsColor.greenComponent),
                                blue: Double(nsColor.blueComponent)
                            )
                        }
                    }
            }

            Divider().frame(height: 18)

            if document.selectedTool == .text {
                HStack(spacing: 6) {
                    Text("Font")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Slider(value: $document.fontSize, in: 12...72, step: 2)
                        .frame(width: 90)
                    Text("\(Int(document.fontSize))pt")
                        .font(.caption.monospacedDigit())
                        .frame(width: 34)
                    Toggle("BG", isOn: $document.textHasBackground)
                        .toggleStyle(.checkbox)
                        .font(.caption)
                }
            } else {
                HStack(spacing: 6) {
                    Text("Size")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    ForEach([2.0, 4.0, 8.0, 14.0], id: \.self) { width in
                        Circle()
                            .fill(document.lineWidth == width ? Color.accentColor : Color.secondary.opacity(0.45))
                            .frame(width: min(max(width + 4, 7), 18), height: min(max(width + 4, 7), 18))
                            .onTapGesture {
                                document.lineWidth = width
                            }
                            .help("\(Int(width))px")
                    }
                    Slider(value: $document.lineWidth, in: 1...24, step: 1)
                        .frame(width: 80)
                    Text("\(Int(document.lineWidth))px")
                        .font(.caption.monospacedDigit())
                        .frame(width: 32)
                }

                if document.selectedTool == .rectangle || document.selectedTool == .ellipse {
                    Divider().frame(height: 18)
                    Toggle("Fill", isOn: $document.fillShapes)
                        .toggleStyle(.checkbox)
                        .font(.caption)
                    Text("Hold ⇧ for square/circle")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }

            Spacer()

            Picker("BG", selection: $document.background) {
                ForEach(WhiteboardBackground.allCases) { bg in
                    if bg != .image || document.baseImage != nil {
                        Text(bg.label).tag(bg)
                    }
                }
            }
            .pickerStyle(.menu)
            .frame(width: 130)

            Text("\(Int(document.canvasSize.width))×\(Int(document.canvasSize.height))")
                .font(.caption.monospacedDigit())
                .foregroundStyle(.secondary)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 7)
        .background(.bar)
    }

    private func showToast(_ message: String) {
        withAnimation(.easeOut(duration: 0.18)) {
            toastMessage = message
        }
        Task {
            try? await Task.sleep(for: .seconds(1.8))
            withAnimation(.easeIn(duration: 0.22)) {
                if toastMessage == message {
                    toastMessage = nil
                }
            }
        }
    }

    private func installLocalKeyMonitor() {
        removeLocalKeyMonitor()
        keyMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [self] event in
            // Suppress single-key shortcuts while editing a text box.
            let isTyping = document.editingTextItemID != nil || (NSApp.keyWindow?.firstResponder is NSTextView)
            let flags = event.modifierFlags.intersection(.deviceIndependentFlagsMask)

            if flags.contains(.command) {
                guard let chars = event.charactersIgnoringModifiers?.lowercased() else { return event }
                switch chars {
                case "z":
                    if flags.contains(.shift) {
                        document.redo()
                    } else {
                        document.undo()
                    }
                    return nil
                case "s":
                    if flags.contains(.shift) {
                        if let url = controller.saveDocument(document, askLocation: true) {
                            showToast("Saved \(url.lastPathComponent)")
                        }
                    } else {
                        if let url = controller.saveDocument(document, askLocation: false) {
                            showToast("Saved \(url.lastPathComponent)")
                        }
                    }
                    return nil
                case "c" where !isTyping:
                    controller.copyDocument(document)
                    showToast("Copied to clipboard")
                    return nil
                case "\r":
                    if controller.saveDocument(document, askLocation: false) != nil {
                        controller.closeWhiteboard()
                    }
                    return nil
                default:
                    return event
                }
            }

            if isTyping {
                return event
            }

            if event.keyCode == 51 || event.keyCode == 117 { // Delete / Forward Delete
                if let selectedID = document.selectedItemID {
                    document.removeItem(id: selectedID)
                    return nil
                }
            }

            if event.keyCode == 53 { // Escape
                if document.selectedItemID != nil {
                    document.selectedItemID = nil
                    return nil
                }
                return event
            }

            if let chars = event.charactersIgnoringModifiers, let first = chars.first,
               !flags.contains(.control), !flags.contains(.option),
               let tool = DrawingTool.from(keyCharacter: first) {
                document.selectedTool = tool
                return nil
            }

            return event
        }
    }

    private func removeLocalKeyMonitor() {
        if let keyMonitor {
            NSEvent.removeMonitor(keyMonitor)
            self.keyMonitor = nil
        }
    }
}
