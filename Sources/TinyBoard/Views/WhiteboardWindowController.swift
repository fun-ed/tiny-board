import AppKit
import SwiftUI

@MainActor
public final class WhiteboardWindowController: NSObject, NSWindowDelegate {
    private var window: NSWindow?
    private let controller: AppController

    public init(controller: AppController) {
        self.controller = controller
    }

    public func show(document: AnnotationDocument) {
        let rootView = WhiteboardEditorView(document: document, controller: controller)
        let hostingController = NSHostingController(rootView: rootView)

        if let existing = window {
            existing.contentViewController = hostingController
            existing.makeKeyAndOrderFront(nil)
            NSApp.activate(ignoringOtherApps: true)
            return
        }

        let targetSize = initialWindowSize(for: document.canvasSize)
        let newWindow = NSWindow(
            contentRect: NSRect(origin: .zero, size: targetSize),
            styleMask: [.titled, .closable, .miniaturizable, .resizable],
            backing: .buffered,
            defer: false
        )
        newWindow.title = "TinyBoard Whiteboard"
        newWindow.contentViewController = hostingController
        newWindow.minSize = NSSize(width: 820, height: 560)
        newWindow.center()
        newWindow.delegate = self
        newWindow.isReleasedWhenClosed = false
        window = newWindow

        newWindow.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    public func close() {
        window?.close()
    }

    private func initialWindowSize(for canvasSize: CGSize) -> NSSize {
        let screenSize = NSScreen.main?.visibleFrame.size ?? CGSize(width: 1440, height: 900)
        let maxW = screenSize.width * 0.86
        let maxH = screenSize.height * 0.86
        let chromeH: CGFloat = 110
        let scale = min(maxW / max(canvasSize.width, 1), (maxH - chromeH) / max(canvasSize.height, 1), 1.0)
        let width = max(canvasSize.width * scale + 64, 920)
        let height = max(canvasSize.height * scale + chromeH + 40, 620)
        return NSSize(width: min(width, maxW), height: min(height, maxH))
    }
}
