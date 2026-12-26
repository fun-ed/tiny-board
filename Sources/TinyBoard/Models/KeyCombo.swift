import Carbon.HIToolbox
import Foundation

public struct KeyCombo: Sendable, Codable, Equatable, Hashable {
    public var keyCode: UInt32
    public var carbonModifiers: UInt32

    public init(keyCode: UInt32, carbonModifiers: UInt32) {
        self.keyCode = keyCode
        self.carbonModifiers = carbonModifiers
    }

    public var isEmpty: Bool {
        carbonModifiers == 0 && keyCode == 0
    }

    public var hasRequiredModifier: Bool {
        (carbonModifiers & UInt32(controlKey | optionKey | cmdKey)) != 0
    }

    public var displayString: String {
        guard !isEmpty else { return "None" }
        var parts: [String] = []
        if carbonModifiers & UInt32(controlKey) != 0 { parts.append("⌃") }
        if carbonModifiers & UInt32(optionKey) != 0 { parts.append("⌥") }
        if carbonModifiers & UInt32(shiftKey) != 0 { parts.append("⇧") }
        if carbonModifiers & UInt32(cmdKey) != 0 { parts.append("⌘") }
        parts.append(Self.keyLabel(for: keyCode))
        return parts.joined()
    }

    public static func keyLabel(for keyCode: UInt32) -> String {
        switch Int(keyCode) {
        case kVK_ANSI_0: return "0"
        case kVK_ANSI_1: return "1"
        case kVK_ANSI_2: return "2"
        case kVK_ANSI_3: return "3"
        case kVK_ANSI_4: return "4"
        case kVK_ANSI_5: return "5"
        case kVK_ANSI_6: return "6"
        case kVK_ANSI_7: return "7"
        case kVK_ANSI_8: return "8"
        case kVK_ANSI_9: return "9"
        case kVK_ANSI_A: return "A"
        case kVK_ANSI_B: return "B"
        case kVK_ANSI_C: return "C"
        case kVK_ANSI_D: return "D"
        case kVK_ANSI_E: return "E"
        case kVK_ANSI_F: return "F"
        case kVK_ANSI_G: return "G"
        case kVK_ANSI_H: return "H"
        case kVK_ANSI_I: return "I"
        case kVK_ANSI_J: return "J"
        case kVK_ANSI_K: return "K"
        case kVK_ANSI_L: return "L"
        case kVK_ANSI_M: return "M"
        case kVK_ANSI_N: return "N"
        case kVK_ANSI_O: return "O"
        case kVK_ANSI_P: return "P"
        case kVK_ANSI_Q: return "Q"
        case kVK_ANSI_R: return "R"
        case kVK_ANSI_S: return "S"
        case kVK_ANSI_T: return "T"
        case kVK_ANSI_U: return "U"
        case kVK_ANSI_V: return "V"
        case kVK_ANSI_W: return "W"
        case kVK_ANSI_X: return "X"
        case kVK_ANSI_Y: return "Y"
        case kVK_ANSI_Z: return "Z"
        case kVK_Space: return "Space"
        case kVK_Return: return "↩"
        case kVK_Escape: return "⎋"
        case kVK_Delete: return "⌫"
        case kVK_F1: return "F1"
        case kVK_F2: return "F2"
        case kVK_F3: return "F3"
        case kVK_F4: return "F4"
        case kVK_F5: return "F5"
        case kVK_F6: return "F6"
        case kVK_F7: return "F7"
        case kVK_F8: return "F8"
        case kVK_F9: return "F9"
        case kVK_F10: return "F10"
        case kVK_F11: return "F11"
        case kVK_F12: return "F12"
        default: return "Key\(keyCode)"
        }
    }

    public static let defaultRegionCapture = KeyCombo(
        keyCode: UInt32(kVK_ANSI_5),
        carbonModifiers: UInt32(controlKey | shiftKey)
    )

    public static let defaultFullScreenCapture = KeyCombo(
        keyCode: UInt32(kVK_ANSI_4),
        carbonModifiers: UInt32(controlKey | shiftKey)
    )

    public static let defaultWindowCapture = KeyCombo(
        keyCode: UInt32(kVK_ANSI_6),
        carbonModifiers: UInt32(controlKey | shiftKey)
    )

    public static let defaultBlankWhiteboard = KeyCombo(
        keyCode: UInt32(kVK_ANSI_W),
        carbonModifiers: UInt32(controlKey | shiftKey)
    )

    public static let defaultScreenOverlay = KeyCombo(
        keyCode: UInt32(kVK_ANSI_D),
        carbonModifiers: UInt32(controlKey | shiftKey)
    )

    public static let defaultToggleClickThrough = KeyCombo(
        keyCode: UInt32(kVK_ANSI_X),
        carbonModifiers: UInt32(controlKey | shiftKey)
    )
}

public enum HotKeyAction: String, Sendable, Codable, CaseIterable, Identifiable {
    case captureRegion
    case captureFullScreen
    case captureWindow
    case openWhiteboard
    case openScreenOverlay
    case toggleOverlayClickThrough

    public var id: String { rawValue }

    public var label: String {
        switch self {
        case .captureRegion: return "Capture Region"
        case .captureFullScreen: return "Capture Full Screen"
        case .captureWindow: return "Capture Window"
        case .openWhiteboard: return "New Blank Whiteboard"
        case .openScreenOverlay: return "Draw on Screen (Overlay)"
        case .toggleOverlayClickThrough: return "Toggle Click-Through (Overlay)"
        }
    }

    public var defaultCombo: KeyCombo {
        switch self {
        case .captureRegion: return .defaultRegionCapture
        case .captureFullScreen: return .defaultFullScreenCapture
        case .captureWindow: return .defaultWindowCapture
        case .openWhiteboard: return .defaultBlankWhiteboard
        case .openScreenOverlay: return .defaultScreenOverlay
        case .toggleOverlayClickThrough: return .defaultToggleClickThrough
        }
    }

    public var carbonID: UInt32 {
        switch self {
        case .captureRegion: return 1
        case .captureFullScreen: return 2
        case .captureWindow: return 3
        case .openWhiteboard: return 4
        case .openScreenOverlay: return 5
        case .toggleOverlayClickThrough: return 6
        }
    }
}
