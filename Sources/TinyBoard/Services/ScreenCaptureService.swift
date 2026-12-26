import AppKit
import CoreGraphics
import Foundation
import ScreenCaptureKit

public enum ScreenCaptureError: Error, LocalizedError {
    case permissionDenied
    case displayNotFound
    case windowNotFound
    case captureFailed(String)

    public var errorDescription: String? {
        switch self {
        case .permissionDenied:
            return "Screen Recording permission is required. Enable TinyBoard in System Settings → Privacy & Security → Screen Recording."
        case .displayNotFound:
            return "Could not find the active display."
        case .windowNotFound:
            return "Could not find a window under the cursor."
        case let .captureFailed(message):
            return "Capture failed: \(message)"
        }
    }
}

public enum ScreenCaptureService {
    public static func hasPermission() -> Bool {
        CGPreflightScreenCaptureAccess()
    }

    @discardableResult
    public static func requestPermission() -> Bool {
        CGRequestScreenCaptureAccess()
    }

    public static func openPermissionSettings() {
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_ScreenCapture") {
            NSWorkspace.shared.open(url)
        }
    }

    @MainActor
    public static func activeScreenUnderCursor() -> NSScreen? {
        let mouseLocation = NSEvent.mouseLocation
        return NSScreen.screens.first(where: { $0.frame.contains(mouseLocation) }) ?? NSScreen.main
    }

    @MainActor
    public static func captureFullScreen(screen: NSScreen? = nil) async throws -> CGImage {
        let targetScreen = screen ?? activeScreenUnderCursor()
        guard let targetScreen,
              let displayID = targetScreen.deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? CGDirectDisplayID else {
            throw ScreenCaptureError.displayNotFound
        }
        let scale = targetScreen.backingScaleFactor
        let content = try await shareableContent()
        guard let display = content.displays.first(where: { $0.displayID == displayID }) else {
            throw ScreenCaptureError.displayNotFound
        }

        let filter = SCContentFilter(display: display, excludingWindows: [])
        let config = SCStreamConfiguration()
        config.width = Int(CGFloat(display.width) * scale)
        config.height = Int(CGFloat(display.height) * scale)
        config.showsCursor = false
        config.capturesAudio = false

        return try await SCScreenshotManager.captureImage(contentFilter: filter, configuration: config)
    }

    @MainActor
    public static func captureRegion(globalRect: CGRect, on screen: NSScreen) async throws -> CGImage {
        guard let displayID = screen.deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? CGDirectDisplayID else {
            throw ScreenCaptureError.displayNotFound
        }
        let content = try await shareableContent()
        guard let display = content.displays.first(where: { $0.displayID == displayID }) else {
            throw ScreenCaptureError.displayNotFound
        }

        let localX = globalRect.origin.x - screen.frame.origin.x
        // Convert AppKit bottom-left coordinates into Display top-left coordinates.
        let localY = screen.frame.height - (globalRect.origin.y - screen.frame.origin.y) - globalRect.height
        let sourceRect = CGRect(x: localX, y: localY, width: globalRect.width, height: globalRect.height)
            .intersection(CGRect(origin: .zero, size: screen.frame.size))

        guard sourceRect.width >= 2, sourceRect.height >= 2 else {
            throw ScreenCaptureError.captureFailed("Selected region is too small.")
        }

        let scale = screen.backingScaleFactor
        let filter = SCContentFilter(display: display, excludingWindows: [])
        let config = SCStreamConfiguration()
        config.sourceRect = sourceRect
        config.width = Int((sourceRect.width * scale).rounded())
        config.height = Int((sourceRect.height * scale).rounded())
        config.showsCursor = false
        config.capturesAudio = false

        return try await SCScreenshotManager.captureImage(contentFilter: filter, configuration: config)
    }

    @MainActor
    public static func captureWindowUnderCursor(excludingPID: pid_t = ProcessInfo.processInfo.processIdentifier) async throws -> CGImage {
        let content = try await shareableContent()
        let mouseLocation = NSEvent.mouseLocation
        guard let primaryHeight = NSScreen.screens.first?.frame.height else {
            throw ScreenCaptureError.displayNotFound
        }
        // Convert AppKit mouse coordinate (bottom-left) to Quartz coordinate (top-left).
        let quartzPoint = CGPoint(x: mouseLocation.x, y: primaryHeight - mouseLocation.y)

        let candidate = content.windows.first { window in
            guard window.owningApplication?.processID != excludingPID,
                  window.isOnScreen,
                  window.windowLayer == 0,
                  window.frame.width > 40,
                  window.frame.height > 40 else {
                return false
            }
            return window.frame.contains(quartzPoint)
        }

        guard let window = candidate else {
            throw ScreenCaptureError.windowNotFound
        }

        let scale = activeScreenUnderCursor()?.backingScaleFactor ?? 2.0
        let filter = SCContentFilter(desktopIndependentWindow: window)
        let config = SCStreamConfiguration()
        config.width = Int((window.frame.width * scale).rounded())
        config.height = Int((window.frame.height * scale).rounded())
        config.showsCursor = false
        config.capturesAudio = false

        return try await SCScreenshotManager.captureImage(contentFilter: filter, configuration: config)
    }

    private static func shareableContent() async throws -> SCShareableContent {
        do {
            return try await SCShareableContent.excludingDesktopWindows(false, onScreenWindowsOnly: true)
        } catch {
            if !hasPermission() {
                throw ScreenCaptureError.permissionDenied
            }
            throw ScreenCaptureError.captureFailed(error.localizedDescription)
        }
    }
}
