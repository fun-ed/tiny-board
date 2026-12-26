import AppKit
import CoreGraphics
import Foundation

@MainActor
public enum MonitorService {
    public static func detectMonitors() -> [MonitorInfo] {
        let screens = NSScreen.screens
        let mainDisplayID = CGMainDisplayID()
        return screens.enumerated().compactMap { offset, screen in
            guard let displayID = displayID(for: screen) else { return nil }
            let scale = screen.backingScaleFactor
            let pixelW = Int((screen.frame.width * scale).rounded())
            let pixelH = Int((screen.frame.height * scale).rounded())
            return MonitorInfo(
                displayID: displayID,
                index: offset + 1,
                localizedName: screen.localizedName,
                pixelWidth: pixelW,
                pixelHeight: pixelH,
                isMain: displayID == mainDisplayID
            )
        }
    }

    public static func displayID(for screen: NSScreen) -> UInt32? {
        guard let num = screen.deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? CGDirectDisplayID else {
            return nil
        }
        return num
    }

    public static func resolveScreen(preferredDisplayID: UInt32?) -> NSScreen? {
        if let preferredDisplayID,
           let matched = NSScreen.screens.first(where: { displayID(for: $0) == preferredDisplayID }) {
            return matched
        }
        let mouseLocation = NSEvent.mouseLocation
        return NSScreen.screens.first(where: { $0.frame.contains(mouseLocation) }) ?? NSScreen.main ?? NSScreen.screens.first
    }
}
