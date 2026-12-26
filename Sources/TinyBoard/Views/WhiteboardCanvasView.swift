import AppKit
import SwiftUI

struct WhiteboardCanvasView: View {
    @Bindable var document: AnnotationDocument

    @State private var draftItem: AnnotationItem?
    @State private var dragStart: CanvasPoint?
    @State private var lastDragLocation: CanvasPoint?
    @State private var didRecordEraseUndo = false
    @State private var isShiftPressed = false
    @FocusState private var focusedTextID: UUID?

    var body: some View {
        GeometryReader { geo in
            let fitScale = computeFitScale(container: geo.size, canvas: document.canvasSize)
            let displaySize = CGSize(
                width: document.canvasSize.width * fitScale,
                height: document.canvasSize.height * fitScale
            )

            ZStack {
                Color(nsColor: .windowBackgroundColor).opacity(0.6)

                ZStack(alignment: .topLeading) {
                    Canvas { context, size in
                        context.withCGContext { cgCtx in
                            cgCtx.saveGState()
                            cgCtx.scaleBy(x: fitScale, y: fitScale)
                            let logicalBounds = CGRect(origin: .zero, size: document.canvasSize)
                            ImageExportService.drawBackground(
                                document.background,
                                baseImage: document.baseImage,
                                in: logicalBounds,
                                ctx: cgCtx
                            )
                            cgCtx.setLineCap(.round)
                            cgCtx.setLineJoin(.round)
                            for item in document.items {
                                if item.id == document.editingTextItemID {
                                    continue
                                }
                                ImageExportService.draw(item: item, in: cgCtx)
                            }
                            if let draft = draftItem {
                                ImageExportService.draw(item: draft, in: cgCtx)
                            }
                            if let selectedID = document.selectedItemID,
                               let selected = document.items.first(where: { $0.id == selectedID }) {
                                let box = selected.boundingBox.expanded(by: 4).cgRect
                                cgCtx.setStrokeColor(RGBAColor.blue.cgColor)
                                cgCtx.setLineWidth(1.5 / fitScale)
                                cgCtx.setLineDash(phase: 0, lengths: [6 / fitScale, 4 / fitScale])
                                cgCtx.stroke(box)
                            }
                            cgCtx.restoreGState()
                        }
                    }
                    .frame(width: displaySize.width, height: displaySize.height)
                    .contentShape(Rectangle())
                    .gesture(drawingGesture(fitScale: fitScale))
                    .onTapGesture(count: 2) { location in
                        let canvasPoint = CanvasPoint(x: location.x / fitScale, y: location.y / fitScale)
                        if let hitID = document.topItemID(at: canvasPoint),
                           let item = document.items.first(where: { $0.id == hitID }),
                           case .text = item.payload {
                            document.selectedItemID = hitID
                            document.editingTextItemID = hitID
                            focusedTextID = hitID
                        }
                    }

                    if let editingID = document.editingTextItemID,
                       let item = document.items.first(where: { $0.id == editingID }),
                       case let .text(origin, text, fontSize, color, hasBackground) = item.payload {
                        InlineTextEditor(
                            text: Binding(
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
                            ),
                            fontSize: fontSize * fitScale,
                            color: color,
                            hasBackground: hasBackground,
                            onCommit: {
                                commitEditingText()
                            }
                        )
                        .focused($focusedTextID, equals: editingID)
                        .offset(x: origin.x * fitScale, y: origin.y * fitScale)
                        .onAppear {
                            focusedTextID = editingID
                        }
                    }
                }
                .frame(width: displaySize.width, height: displaySize.height)
                .shadow(color: .black.opacity(0.22), radius: 14, x: 0, y: 6)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .onChange(of: focusedTextID) { _, newValue in
            if newValue == nil && document.editingTextItemID != nil {
                commitEditingText()
            }
        }
        .onChange(of: document.selectedTool) { _, newTool in
            if newTool != .text && document.editingTextItemID != nil {
                commitEditingText()
            }
            if newTool != .select {
                document.selectedItemID = nil
            }
        }
    }

    private func computeFitScale(container: CGSize, canvas: CGSize) -> CGFloat {
        let padding: CGFloat = 32
        let availW = max(container.width - padding * 2, 100)
        let availH = max(container.height - padding * 2, 100)
        let scaleX = availW / max(canvas.width, 1)
        let scaleY = availH / max(canvas.height, 1)
        return min(scaleX, scaleY, 1.0)
    }

    private func drawingGesture(fitScale: CGFloat) -> some Gesture {
        DragGesture(minimumDistance: 0)
            .onChanged { value in
                isShiftPressed = NSEvent.modifierFlags.contains(.shift)
                let start = CanvasPoint(
                    x: value.startLocation.x / fitScale,
                    y: value.startLocation.y / fitScale
                )
                let current = CanvasPoint(
                    x: value.location.x / fitScale,
                    y: value.location.y / fitScale
                )

                if document.editingTextItemID != nil {
                    commitEditingText()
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
                            var updatedPoints = points
                            updatedPoints.append(current)
                            draft.payload = .stroke(points: updatedPoints, color: color, lineWidth: width, isHighlighter: hl)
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
                    let hasArrow = document.selectedTool == .arrow
                    draftItem = AnnotationItem(
                        payload: .line(
                            start: start,
                            end: current,
                            color: document.strokeColor,
                            lineWidth: document.lineWidth,
                            hasArrow: hasArrow
                        )
                    )

                case .rectangle:
                    let rect = CanvasRect(from: start, to: current, squareLocked: isShiftPressed)
                    draftItem = AnnotationItem(
                        payload: .rectangle(
                            rect: rect,
                            color: document.strokeColor,
                            lineWidth: document.lineWidth,
                            isFilled: document.fillShapes,
                            cornerRadius: 4
                        )
                    )

                case .ellipse:
                    let rect = CanvasRect(from: start, to: current, squareLocked: isShiftPressed)
                    draftItem = AnnotationItem(
                        payload: .ellipse(
                            rect: rect,
                            color: document.strokeColor,
                            lineWidth: document.lineWidth,
                            isFilled: document.fillShapes
                        )
                    )

                case .eraser:
                    let erased = document.erase(at: current, tolerance: max(document.lineWidth * 1.6, 12), recordUndo: !didRecordEraseUndo)
                    if erased {
                        didRecordEraseUndo = true
                    }

                case .text:
                    break
                }
            }
            .onEnded { value in
                let start = CanvasPoint(
                    x: value.startLocation.x / fitScale,
                    y: value.startLocation.y / fitScale
                )

                if document.selectedTool == .text {
                    if document.editingTextItemID == nil {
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
                        focusedTextID = item.id
                    }
                } else if let draft = draftItem {
                    document.addItem(draft, recordUndo: true)
                    draftItem = nil
                }

                dragStart = nil
                lastDragLocation = nil
                didRecordEraseUndo = false
            }
    }

    private func commitEditingText() {
        guard let editingID = document.editingTextItemID else { return }
        if let item = document.items.first(where: { $0.id == editingID }),
           case let .text(_, value, _, _, _) = item.payload {
            document.updateText(id: editingID, newText: value, removeIfEmpty: true)
        }
        document.editingTextItemID = nil
        focusedTextID = nil
    }
}

private struct InlineTextEditor: View {
    @Binding var text: String
    let fontSize: Double
    let color: RGBAColor
    let hasBackground: Bool
    let onCommit: () -> Void

    var body: some View {
        let isLightText = (color.red * 0.299 + color.green * 0.587 + color.blue * 0.114) > 0.65
        TextField("Type text...", text: $text, axis: .vertical)
            .textFieldStyle(.plain)
            .font(.system(size: max(fontSize, 10), weight: .medium))
            .foregroundStyle(Color(red: color.red, green: color.green, blue: color.blue, opacity: color.alpha))
            .padding(.horizontal, hasBackground ? 10 : 4)
            .padding(.vertical, hasBackground ? 7 : 3)
            .frame(minWidth: 120, alignment: .leading)
            .background(
                Group {
                    if hasBackground {
                        RoundedRectangle(cornerRadius: 8)
                            .fill(isLightText ? Color.black.opacity(0.85) : Color.white.opacity(0.92))
                            .overlay(
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(Color.accentColor, lineWidth: 1.5)
                            )
                    } else {
                        RoundedRectangle(cornerRadius: 6)
                            .stroke(Color.accentColor, style: StrokeStyle(lineWidth: 1.2, dash: [4, 3]))
                    }
                }
            )
            .onSubmit {
                onCommit()
            }
    }
}
