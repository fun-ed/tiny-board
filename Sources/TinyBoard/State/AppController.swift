import AppKit
import Foundation
import Observation

@MainActor
@Observable
public final class AppController {
    public let settingsStore: SettingsStore
    public let hotKeyManager: GlobalHotKeyManager
    private let overlayController: SelectionOverlayController
    private var screenOverlayController: ScreenOverlayController?
    private var whiteboardController: WhiteboardWindowController?
    private var screenObserver: NSObjectProtocol?

    public var monitors: [MonitorInfo] = []
    public var lastStatusMessage: String?
    public var lastErrorMessage: String?
    public var isCapturing: Bool = false

    public init(settingsStore: SettingsStore = SettingsStore()) {
        self.settingsStore = settingsStore
        self.hotKeyManager = GlobalHotKeyManager()
        self.overlayController = SelectionOverlayController()
        refreshMonitors()
        observeScreenChanges()
        startHotKeys()
    }

    public func refreshMonitors() {
        monitors = MonitorService.detectMonitors()
        if let preferred = settingsStore.settings.targetDisplayID,
           !monitors.contains(where: { $0.displayID == preferred }) {
            settingsStore.settings.targetDisplayID = nil
        }
    }

    public func targetScreen() -> NSScreen? {
        MonitorService.resolveScreen(preferredDisplayID: settingsStore.settings.targetDisplayID)
    }

    private func observeScreenChanges() {
        screenObserver = NotificationCenter.default.addObserver(
            forName: NSApplication.didChangeScreenParametersNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor in
                self?.refreshMonitors()
            }
        }
    }

    public func startHotKeys() {
        hotKeyManager.start { [weak self] action in
            guard let self else { return }
            self.handle(action: action)
        }
        syncHotKeys()
    }

    public func syncHotKeys() {
        hotKeyManager.apply(shortcuts: settingsStore.settings.shortcuts)
    }

    public func handle(action: HotKeyAction) {
        switch action {
        case .captureRegion:
            Task { await captureRegionFlow() }
        case .captureFullScreen:
            Task { await captureFullScreenFlow() }
        case .captureWindow:
            Task { await captureWindowFlow() }
        case .openWhiteboard:
            openBlankWhiteboard()
        case .openScreenOverlay:
            toggleScreenOverlay()
        case .toggleOverlayClickThrough:
            screenOverlayController?.toggleClickThrough()
        }
    }

    public func toggleScreenOverlay() {
        refreshMonitors()
        if screenOverlayController == nil {
            screenOverlayController = ScreenOverlayController(controller: self)
        }
        screenOverlayController?.toggle(on: targetScreen())
    }

    public func openBlankWhiteboard() {
        let doc = AnnotationDocument(
            baseImage: nil,
            canvasSize: CGSize(width: 1280, height: 800),
            background: settingsStore.settings.defaultBlankBackground
        )
        showWhiteboard(document: doc)
    }

    public func captureRegionFlow() async {
        guard !isCapturing else { return }
        isCapturing = true
        defer { isCapturing = false }

        guard ensurePermission() else { return }
        let selection = await overlayController.selectRegion()
        // Allow overlay panels to clear before capturing.
        try? await Task.sleep(for: .milliseconds(80))

        switch selection {
        case .cancelled:
            return
        case let .region(rect, screenFrame):
            guard let screen = NSScreen.screens.first(where: { $0.frame == screenFrame }) ?? NSScreen.main else {
                lastErrorMessage = ScreenCaptureError.displayNotFound.localizedDescription
                return
            }
            await runCountdownIfNeeded()
            do {
                let image = try await ScreenCaptureService.captureRegion(globalRect: rect, on: screen)
                handleCapturedImage(image)
            } catch {
                presentError(error)
            }
        case let .fullScreen(screenFrame):
            let screen = NSScreen.screens.first(where: { $0.frame == screenFrame }) ?? NSScreen.main
            await runCountdownIfNeeded()
            do {
                let image = try await ScreenCaptureService.captureFullScreen(screen: screen)
                handleCapturedImage(image)
            } catch {
                presentError(error)
            }
        }
    }

    public func captureFullScreenFlow() async {
        guard !isCapturing else { return }
        isCapturing = true
        defer { isCapturing = false }

        guard ensurePermission() else { return }
        await runCountdownIfNeeded()
        do {
            let image = try await ScreenCaptureService.captureFullScreen(screen: targetScreen())
            handleCapturedImage(image)
        } catch {
            presentError(error)
        }
    }

    public func captureWindowFlow() async {
        guard !isCapturing else { return }
        isCapturing = true
        defer { isCapturing = false }

        guard ensurePermission() else { return }
        await runCountdownIfNeeded()
        do {
            let image = try await ScreenCaptureService.captureWindowUnderCursor()
            handleCapturedImage(image)
        } catch {
            presentError(error)
        }
    }

    public func openImageFile(_ url: URL) {
        guard let nsImage = NSImage(contentsOf: url),
              let cgImage = nsImage.cgImage(forProposedRect: nil, context: nil, hints: nil) else {
            lastErrorMessage = "Could not load image at \(url.lastPathComponent)."
            return
        }
        let doc = AnnotationDocument(baseImage: cgImage)
        showWhiteboard(document: doc)
    }

    public func openSaveDirectory() {
        if let dir = try? settingsStore.ensureSaveDirectory() {
            NSWorkspace.shared.open(dir)
        }
    }

    public func saveDocument(_ document: AnnotationDocument, askLocation: Bool = false) -> URL? {
        do {
            let image = try ImageExportService.renderComposite(
                baseImage: document.baseImage,
                canvasSize: document.canvasSize,
                background: document.background,
                items: document.items,
                scale: 1.0
            )
            let format = settingsStore.settings.exportFormat
            let targetURL: URL
            if askLocation {
                let panel = NSSavePanel()
                panel.allowedContentTypes = format == .png ? [.png] : [.jpeg]
                panel.nameFieldStringValue = ImageExportService.timestampedFilename(format: format)
                if let dir = try? settingsStore.ensureSaveDirectory() {
                    panel.directoryURL = dir
                }
                guard panel.runModal() == .OK, let chosen = panel.url else {
                    return nil
                }
                targetURL = chosen
            } else {
                let dir = try settingsStore.ensureSaveDirectory()
                targetURL = dir.appendingPathComponent(ImageExportService.timestampedFilename(format: format))
            }

            try ImageExportService.save(
                image: image,
                to: targetURL,
                format: format,
                jpegQuality: settingsStore.settings.jpegQuality
            )
            if settingsStore.settings.autoCopyOnSave {
                ImageExportService.copyToClipboard(image: image)
            }
            settingsStore.recordSavedFile(targetURL)
            lastStatusMessage = "Saved \(targetURL.lastPathComponent)"
            lastErrorMessage = nil
            return targetURL
        } catch {
            presentError(error)
            return nil
        }
    }

    public func copyDocument(_ document: AnnotationDocument) {
        do {
            let image = try ImageExportService.renderComposite(
                baseImage: document.baseImage,
                canvasSize: document.canvasSize,
                background: document.background,
                items: document.items,
                scale: 1.0
            )
            ImageExportService.copyToClipboard(image: image)
            lastStatusMessage = "Copied screenshot to clipboard"
            lastErrorMessage = nil
        } catch {
            presentError(error)
        }
    }

    public func closeWhiteboard() {
        whiteboardController?.close()
    }

    private func handleCapturedImage(_ image: CGImage) {
        if settingsStore.settings.playShutterSound {
            NSSound(named: "Grab")?.play()
        }
        if settingsStore.settings.autoOpenWhiteboard {
            let doc = AnnotationDocument(baseImage: image)
            showWhiteboard(document: doc)
        } else {
            let doc = AnnotationDocument(baseImage: image)
            _ = saveDocument(doc, askLocation: false)
        }
    }

    private func showWhiteboard(document: AnnotationDocument) {
        if whiteboardController == nil {
            whiteboardController = WhiteboardWindowController(controller: self)
        }
        whiteboardController?.show(document: document)
    }

    private func ensurePermission() -> Bool {
        if ScreenCaptureService.hasPermission() {
            return true
        }
        let granted = ScreenCaptureService.requestPermission()
        if !granted {
            lastErrorMessage = ScreenCaptureError.permissionDenied.localizedDescription
            showAlert(
                title: "Screen Recording Permission Required",
                message: ScreenCaptureError.permissionDenied.localizedDescription,
                actionTitle: "Open System Settings"
            ) {
                ScreenCaptureService.openPermissionSettings()
            }
        }
        return granted
    }

    private func runCountdownIfNeeded() async {
        let delay = settingsStore.settings.countdownSeconds
        guard delay > 0 else { return }
        try? await Task.sleep(for: .seconds(delay))
    }

    private func presentError(_ error: Error) {
        lastErrorMessage = error.localizedDescription
        showAlert(title: "TinyBoard", message: error.localizedDescription)
    }

    private func showAlert(
        title: String,
        message: String,
        actionTitle: String? = nil,
        action: (() -> Void)? = nil
    ) {
        let alert = NSAlert()
        alert.messageText = title
        alert.informativeText = message
        alert.alertStyle = .warning
        if let actionTitle {
            alert.addButton(withTitle: actionTitle)
            alert.addButton(withTitle: "Cancel")
        } else {
            alert.addButton(withTitle: "OK")
        }
        let response = alert.runModal()
        if actionTitle != nil, response == .alertFirstButtonReturn {
            action?()
        }
    }
}
