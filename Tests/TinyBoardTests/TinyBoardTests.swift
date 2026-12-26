import Carbon.HIToolbox
import CoreGraphics
import Foundation
import Testing
@testable import TinyBoard

@Suite("AnnotationDocument")
@MainActor
struct AnnotationDocumentTests {
    @Test("Add, undo, and redo annotations")
    func undoRedoFlow() {
        let doc = AnnotationDocument()
        let rect = AnnotationItem(payload: .rectangle(
            rect: CanvasRect(x: 10, y: 10, width: 100, height: 80),
            color: .red,
            lineWidth: 4,
            isFilled: false,
            cornerRadius: 4
        ))
        let circle = AnnotationItem(payload: .ellipse(
            rect: CanvasRect(x: 150, y: 20, width: 60, height: 60),
            color: .blue,
            lineWidth: 3,
            isFilled: true
        ))

        doc.addItem(rect)
        doc.addItem(circle)
        #expect(doc.items.count == 2)
        #expect(doc.canUndo)
        #expect(!doc.canRedo)

        doc.undo()
        #expect(doc.items.count == 1)
        #expect(doc.items.first?.id == rect.id)
        #expect(doc.canRedo)

        doc.redo()
        #expect(doc.items.count == 2)
        #expect(doc.items.last?.id == circle.id)
    }

    @Test("Erase removes hit annotation and supports undo")
    func eraseAndUndo() {
        let doc = AnnotationDocument()
        let stroke = AnnotationItem(payload: .stroke(
            points: [CanvasPoint(x: 0, y: 0), CanvasPoint(x: 100, y: 0)],
            color: .green,
            lineWidth: 4,
            isHighlighter: false
        ))
        doc.addItem(stroke)

        let missed = doc.erase(at: CanvasPoint(x: 50, y: 40), tolerance: 8)
        #expect(!missed)
        #expect(doc.items.count == 1)

        let hit = doc.erase(at: CanvasPoint(x: 50, y: 2), tolerance: 8)
        #expect(hit)
        #expect(doc.items.isEmpty)

        doc.undo()
        #expect(doc.items.count == 1)
    }

    @Test("Move item translates geometry accurately")
    func moveItem() {
        let doc = AnnotationDocument()
        let rect = AnnotationItem(payload: .rectangle(
            rect: CanvasRect(x: 20, y: 30, width: 50, height: 40),
            color: .orange,
            lineWidth: 2,
            isFilled: false,
            cornerRadius: 0
        ))
        doc.addItem(rect)
        doc.moveItem(id: rect.id, dx: 15, dy: -10)

        guard case let .rectangle(moved, _, _, _, _) = doc.items.first?.payload else {
            Issue.record("Expected rectangle payload")
            return
        }
        #expect(moved == CanvasRect(x: 35, y: 20, width: 50, height: 40))
    }

    @Test("Text update removes empty text boxes when requested")
    func updateTextRemovesEmpty() {
        let doc = AnnotationDocument()
        let textItem = AnnotationItem(payload: .text(
            origin: CanvasPoint(x: 10, y: 10),
            text: "Hello",
            fontSize: 20,
            color: .black,
            hasBackground: true
        ))
        doc.addItem(textItem)
        doc.updateText(id: textItem.id, newText: "Updated", removeIfEmpty: true)
        if case let .text(_, value, _, _, _) = doc.items.first?.payload {
            #expect(value == "Updated")
        } else {
            Issue.record("Expected text payload")
        }

        doc.updateText(id: textItem.id, newText: "   \n  ", removeIfEmpty: true)
        #expect(doc.items.isEmpty)
    }

    @Test("Clear annotations is undoable")
    func clearAnnotationsUndoable() {
        let doc = AnnotationDocument()
        doc.addItem(AnnotationItem(payload: .line(
            start: CanvasPoint(x: 0, y: 0),
            end: CanvasPoint(x: 50, y: 50),
            color: .purple,
            lineWidth: 3,
            hasArrow: true
        )))
        doc.clearAnnotations()
        #expect(doc.items.isEmpty)
        doc.undo()
        #expect(doc.items.count == 1)
    }
}

@Suite("HitTesting & Geometry")
struct HitTestTests {
    @Test("Square lock creates equal width and height")
    func squareLock() {
        let rect = CanvasRect(
            from: CanvasPoint(x: 100, y: 100),
            to: CanvasPoint(x: 160, y: 220),
            squareLocked: true
        )
        #expect(rect.width == 120)
        #expect(rect.height == 120)
        #expect(rect.x == 100)
        #expect(rect.y == 100)
    }

    @Test("Hollow rectangle hits border but misses center")
    func hollowRectangleHitTest() {
        let item = AnnotationItem(payload: .rectangle(
            rect: CanvasRect(x: 0, y: 0, width: 200, height: 200),
            color: .red,
            lineWidth: 4,
            isFilled: false,
            cornerRadius: 0
        ))
        #expect(item.hitTest(point: CanvasPoint(x: 0, y: 100), tolerance: 8))
        #expect(item.hitTest(point: CanvasPoint(x: 100, y: 200), tolerance: 8))
        #expect(!item.hitTest(point: CanvasPoint(x: 100, y: 100), tolerance: 8))
    }

    @Test("Filled circle hits center and misses outside")
    func filledCircleHitTest() {
        let item = AnnotationItem(payload: .ellipse(
            rect: CanvasRect(x: 0, y: 0, width: 100, height: 100),
            color: .blue,
            lineWidth: 3,
            isFilled: true
        ))
        #expect(item.hitTest(point: CanvasPoint(x: 50, y: 50), tolerance: 4))
        #expect(!item.hitTest(point: CanvasPoint(x: 105, y: 105), tolerance: 4))
    }

    @Test("Hollow ellipse hits perimeter and misses center")
    func hollowEllipseHitTest() {
        let item = AnnotationItem(payload: .ellipse(
            rect: CanvasRect(x: 0, y: 0, width: 200, height: 100),
            color: .cyan,
            lineWidth: 4,
            isFilled: false
        ))
        #expect(item.hitTest(point: CanvasPoint(x: 100, y: 0), tolerance: 6))
        #expect(!item.hitTest(point: CanvasPoint(x: 100, y: 50), tolerance: 6))
    }

    @Test("DrawingTool shortcut lookup matches keys case-insensitively")
    func toolShortcutLookup() {
        #expect(DrawingTool.from(keyCharacter: "p") == .pen)
        #expect(DrawingTool.from(keyCharacter: "P") == .pen)
        #expect(DrawingTool.from(keyCharacter: "r") == .rectangle)
        #expect(DrawingTool.from(keyCharacter: "o") == .ellipse)
        #expect(DrawingTool.from(keyCharacter: "t") == .text)
        #expect(DrawingTool.from(keyCharacter: "e") == .eraser)
        #expect(DrawingTool.from(keyCharacter: "z") == nil)
    }

    @Test("AnnotationItem Codable round-trip preserves payload")
    func annotationCodableRoundTrip() throws {
        let items: [AnnotationItem] = [
            AnnotationItem(payload: .stroke(points: [CanvasPoint(x: 1, y: 2), CanvasPoint(x: 10, y: 20)], color: .red, lineWidth: 5, isHighlighter: false)),
            AnnotationItem(payload: .line(start: CanvasPoint(x: 0, y: 0), end: CanvasPoint(x: 50, y: 50), color: .blue, lineWidth: 3, hasArrow: true)),
            AnnotationItem(payload: .rectangle(rect: CanvasRect(x: 5, y: 5, width: 40, height: 30), color: .green, lineWidth: 2, isFilled: true, cornerRadius: 6)),
            AnnotationItem(payload: .ellipse(rect: CanvasRect(x: 10, y: 10, width: 50, height: 50), color: .orange, lineWidth: 3, isFilled: false)),
            AnnotationItem(payload: .text(origin: CanvasPoint(x: 15, y: 25), text: "TinyBoard", fontSize: 22, color: .black, hasBackground: true))
        ]
        let data = try JSONEncoder().encode(items)
        let decoded = try JSONDecoder().decode([AnnotationItem].self, from: data)
        #expect(decoded == items)
    }
}

@Suite("KeyCombo & Settings")
struct KeyComboAndSettingsTests {
    @Test("Default shortcut display strings use macOS symbols")
    func keyComboFormatting() {
        #expect(KeyCombo.defaultRegionCapture.displayString == "⌃⇧5")
        #expect(KeyCombo.defaultFullScreenCapture.displayString == "⌃⇧4")
        #expect(KeyCombo.defaultWindowCapture.displayString == "⌃⇧6")
        #expect(KeyCombo.defaultBlankWhiteboard.displayString == "⌃⇧W")
        #expect(KeyCombo.defaultScreenOverlay.displayString == "⌃⇧D")
        #expect(KeyCombo.defaultToggleClickThrough.displayString == "⌃⇧X")
        #expect(KeyCombo.defaultRegionCapture.hasRequiredModifier)
    }

    @Test("MonitorInfo formats readable Screen N label")
    func monitorInfoFormatting() {
        let main = MonitorInfo(
            displayID: 1,
            index: 1,
            localizedName: "Built-in Retina Display",
            pixelWidth: 3420,
            pixelHeight: 2224,
            isMain: true
        )
        let ext = MonitorInfo(
            displayID: 2,
            index: 2,
            localizedName: "DELL U2723QE",
            pixelWidth: 3840,
            pixelHeight: 2160,
            isMain: false
        )
        #expect(main.shortLabel == "Screen 1")
        #expect(main.displayLabel == "Screen 1 — Main (3420×2224)")
        #expect(ext.displayLabel == "Screen 2 — DELL U2723QE (3840×2160)")
    }

    @Test("AppInfo exposes version and GitHub repository URL")
    func appInfoValues() {
        #expect(AppInfo.name == "TinyBoard")
        #expect(AppInfo.repositoryURLString == "https://github.com/fun-ed/tiny-board")
        #expect(AppInfo.versionLabel.hasPrefix("TinyBoard v"))
    }

    @Test("KeyCombo without ctrl/option/cmd fails modifier check")
    func keyComboRequiresModifier() {
        let bare = KeyCombo(keyCode: UInt32(kVK_ANSI_A), carbonModifiers: UInt32(shiftKey))
        #expect(!bare.hasRequiredModifier)
    }

    @Test("SettingsStore persists shortcuts and detects conflicts")
    @MainActor
    func settingsPersistenceAndConflicts() {
        let suiteName = "com.tinyboard.tests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let store = SettingsStore(defaults: defaults)
        let conflict = store.conflictingAction(for: .defaultRegionCapture, excluding: .openWhiteboard)
        #expect(conflict == .captureRegion)

        let custom = KeyCombo(keyCode: UInt32(kVK_ANSI_B), carbonModifiers: UInt32(cmdKey | shiftKey))
        store.setShortcut(custom, for: .openWhiteboard)
        store.settings.exportFormat = .jpeg
        store.settings.targetDisplayID = 42

        let reloaded = SettingsStore(defaults: defaults)
        #expect(reloaded.settings.combo(for: .openWhiteboard) == custom)
        #expect(reloaded.settings.exportFormat == .jpeg)
        #expect(reloaded.settings.targetDisplayID == 42)
    }
}

@Suite("ImageExportService")
struct ImageExportTests {
    @Test("Render composite and encode PNG and JPEG with exact dimensions")
    func renderAndEncode() throws {
        let items: [AnnotationItem] = [
            AnnotationItem(payload: .stroke(
                points: [CanvasPoint(x: 20, y: 20), CanvasPoint(x: 120, y: 80), CanvasPoint(x: 240, y: 40)],
                color: .red,
                lineWidth: 5,
                isHighlighter: false
            )),
            AnnotationItem(payload: .rectangle(
                rect: CanvasRect(x: 60, y: 100, width: 180, height: 90),
                color: .blue,
                lineWidth: 4,
                isFilled: true,
                cornerRadius: 6
            )),
            AnnotationItem(payload: .ellipse(
                rect: CanvasRect(x: 280, y: 100, width: 100, height: 100),
                color: .green,
                lineWidth: 4,
                isFilled: false
            )),
            AnnotationItem(payload: .text(
                origin: CanvasPoint(x: 60, y: 220),
                text: "Hello TinyBoard",
                fontSize: 24,
                color: .black,
                hasBackground: true
            ))
        ]

        let image = try ImageExportService.renderComposite(
            baseImage: nil,
            canvasSize: CGSize(width: 640, height: 360),
            background: .grid,
            items: items,
            scale: 2.0
        )
        #expect(image.width == 1280)
        #expect(image.height == 720)

        let png = try ImageExportService.encode(image: image, format: .png)
        #expect(png.count > 1000)

        let jpeg = try ImageExportService.encode(image: image, format: .jpeg, jpegQuality: 0.9)
        #expect(jpeg.count > 1000)
    }

    @Test("Timestamped filename matches expected format")
    func timestampedFilename() {
        let name = ImageExportService.timestampedFilename(format: .png, date: Date(timeIntervalSince1970: 0))
        #expect(name.hasPrefix("TinyBoard-"))
        #expect(name.hasSuffix(".png"))
    }

    @Test("2560x1440 composite with 100 annotations renders under 500ms")
    func renderPerformanceBudget() throws {
        var items: [AnnotationItem] = []
        items.reserveCapacity(100)
        for i in 0..<100 {
            let x = Double((i * 23) % 2200)
            let y = Double((i * 19) % 1200)
            if i % 3 == 0 {
                items.append(AnnotationItem(payload: .stroke(
                    points: (0..<12).map { CanvasPoint(x: x + Double($0 * 10), y: y + sin(Double($0)) * 20) },
                    color: .red,
                    lineWidth: 4,
                    isHighlighter: false
                )))
            } else if i % 3 == 1 {
                items.append(AnnotationItem(payload: .rectangle(
                    rect: CanvasRect(x: x, y: y, width: 120, height: 80),
                    color: .blue,
                    lineWidth: 3,
                    isFilled: true,
                    cornerRadius: 6
                )))
            } else {
                items.append(AnnotationItem(payload: .text(
                    origin: CanvasPoint(x: x, y: y),
                    text: "Label #\(i)",
                    fontSize: 20,
                    color: .black,
                    hasBackground: true
                )))
            }
        }

        let start = ContinuousClock.now
        let image = try ImageExportService.renderComposite(
            baseImage: nil,
            canvasSize: CGSize(width: 2560, height: 1440),
            background: .dotGrid,
            items: items,
            scale: 1.0
        )
        let elapsed = ContinuousClock.now - start
        #expect(image.width == 2560)
        #expect(image.height == 1440)
        #expect(elapsed < .milliseconds(500))
    }
}
