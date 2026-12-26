import CoreGraphics
import Foundation
import Observation

@MainActor
@Observable
public final class AnnotationDocument {
    public private(set) var items: [AnnotationItem] = []
    public private(set) var undoStack: [[AnnotationItem]] = []
    public private(set) var redoStack: [[AnnotationItem]] = []

    public var baseImage: CGImage?
    public var canvasSize: CGSize
    public var background: WhiteboardBackground

    public var selectedTool: DrawingTool = .pen
    public var strokeColor: RGBAColor = .red
    public var lineWidth: Double = 4.0
    public var fontSize: Double = 22.0
    public var fillShapes: Bool = false
    public var textHasBackground: Bool = true
    public var selectedItemID: UUID?
    public var editingTextItemID: UUID?

    public var canUndo: Bool { !undoStack.isEmpty }
    public var canRedo: Bool { !redoStack.isEmpty }

    public init(
        baseImage: CGImage? = nil,
        canvasSize: CGSize = CGSize(width: 1280, height: 800),
        background: WhiteboardBackground = .white
    ) {
        self.baseImage = baseImage
        if let baseImage {
            self.canvasSize = CGSize(width: baseImage.width, height: baseImage.height)
            self.background = .image
        } else {
            self.canvasSize = canvasSize
            self.background = background
        }
    }

    public func pushUndoSnapshot() {
        undoStack.append(items)
        if undoStack.count > 100 {
            undoStack.removeFirst(undoStack.count - 100)
        }
        redoStack.removeAll(keepingCapacity: true)
    }

    public func addItem(_ item: AnnotationItem, recordUndo: Bool = true) {
        if recordUndo {
            pushUndoSnapshot()
        }
        items.append(item)
    }

    public func updateItem(id: UUID, transform: (inout AnnotationItem) -> Void) {
        guard let idx = items.firstIndex(where: { $0.id == id }) else { return }
        transform(&items[idx])
    }

    public func moveItem(id: UUID, dx: Double, dy: Double) {
        guard let idx = items.firstIndex(where: { $0.id == id }) else { return }
        items[idx] = items[idx].translated(dx: dx, dy: dy)
    }

    @discardableResult
    public func removeItem(id: UUID, recordUndo: Bool = true) -> Bool {
        guard let idx = items.firstIndex(where: { $0.id == id }) else { return false }
        if recordUndo {
            pushUndoSnapshot()
        }
        items.remove(at: idx)
        if selectedItemID == id { selectedItemID = nil }
        if editingTextItemID == id { editingTextItemID = nil }
        return true
    }

    @discardableResult
    public func erase(at point: CanvasPoint, tolerance: Double = 10.0, recordUndo: Bool = true) -> Bool {
        guard let hitIndex = items.lastIndex(where: { $0.hitTest(point: point, tolerance: tolerance) }) else {
            return false
        }
        if recordUndo {
            pushUndoSnapshot()
        }
        let removedID = items.remove(at: hitIndex).id
        if selectedItemID == removedID { selectedItemID = nil }
        if editingTextItemID == removedID { editingTextItemID = nil }
        return true
    }

    public func topItemID(at point: CanvasPoint, tolerance: Double = 10.0) -> UUID? {
        items.last(where: { $0.hitTest(point: point, tolerance: tolerance) })?.id
    }

    public func updateText(id: UUID, newText: String, removeIfEmpty: Bool = true) {
        guard let idx = items.firstIndex(where: { $0.id == id }) else { return }
        let trimmed = newText.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty && removeIfEmpty {
            pushUndoSnapshot()
            items.remove(at: idx)
            if selectedItemID == id { selectedItemID = nil }
            if editingTextItemID == id { editingTextItemID = nil }
            return
        }
        if case let .text(origin, _, size, color, hasBg) = items[idx].payload {
            items[idx].payload = .text(
                origin: origin,
                text: newText,
                fontSize: size,
                color: color,
                hasBackground: hasBg
            )
        }
    }

    public func undo() {
        guard let previous = undoStack.popLast() else { return }
        redoStack.append(items)
        items = previous
        selectedItemID = nil
        editingTextItemID = nil
    }

    public func redo() {
        guard let next = redoStack.popLast() else { return }
        undoStack.append(items)
        items = next
        selectedItemID = nil
        editingTextItemID = nil
    }

    public func clearAnnotations() {
        guard !items.isEmpty else { return }
        pushUndoSnapshot()
        items.removeAll()
        selectedItemID = nil
        editingTextItemID = nil
    }

    public func reset(
        with image: CGImage?,
        canvasSize: CGSize = CGSize(width: 1280, height: 800),
        background: WhiteboardBackground = .white
    ) {
        items.removeAll()
        undoStack.removeAll()
        redoStack.removeAll()
        selectedItemID = nil
        editingTextItemID = nil
        baseImage = image
        if let image {
            self.canvasSize = CGSize(width: image.width, height: image.height)
            self.background = .image
        } else {
            self.canvasSize = canvasSize
            self.background = background
        }
    }
}
