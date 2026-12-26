import Foundation

public enum ExportImageFormat: String, Sendable, Codable, CaseIterable, Identifiable {
    case png
    case jpeg

    public var id: String { rawValue }

    public var fileExtension: String {
        switch self {
        case .png: return "png"
        case .jpeg: return "jpg"
        }
    }

    public var label: String {
        switch self {
        case .png: return "PNG"
        case .jpeg: return "JPEG"
        }
    }
}

public struct AppSettings: Sendable, Codable, Equatable {
    public var saveDirectoryPath: String
    public var exportFormat: ExportImageFormat
    public var jpegQuality: Double
    public var autoOpenWhiteboard: Bool
    public var autoCopyOnSave: Bool
    public var countdownSeconds: Int
    public var playShutterSound: Bool
    public var defaultBlankBackground: WhiteboardBackground
    public var targetDisplayID: UInt32?
    public var shortcuts: [HotKeyAction: KeyCombo]

    public init(
        saveDirectoryPath: String = AppSettings.defaultSaveDirectoryPath,
        exportFormat: ExportImageFormat = .png,
        jpegQuality: Double = 0.92,
        autoOpenWhiteboard: Bool = true,
        autoCopyOnSave: Bool = true,
        countdownSeconds: Int = 0,
        playShutterSound: Bool = true,
        defaultBlankBackground: WhiteboardBackground = .white,
        targetDisplayID: UInt32? = nil,
        shortcuts: [HotKeyAction: KeyCombo] = AppSettings.defaultShortcuts
    ) {
        self.saveDirectoryPath = saveDirectoryPath
        self.exportFormat = exportFormat
        self.jpegQuality = jpegQuality
        self.autoOpenWhiteboard = autoOpenWhiteboard
        self.autoCopyOnSave = autoCopyOnSave
        self.countdownSeconds = countdownSeconds
        self.playShutterSound = playShutterSound
        self.defaultBlankBackground = defaultBlankBackground
        self.targetDisplayID = targetDisplayID
        self.shortcuts = shortcuts
    }

    public static var defaultSaveDirectoryPath: String {
        let desktop = FileManager.default.urls(for: .desktopDirectory, in: .userDomainMask).first
        let url = (desktop ?? URL(fileURLWithPath: NSHomeDirectory()))
            .appendingPathComponent("TinyBoard", isDirectory: true)
        return url.path
    }

    public static var defaultShortcuts: [HotKeyAction: KeyCombo] {
        var map: [HotKeyAction: KeyCombo] = [:]
        for action in HotKeyAction.allCases {
            map[action] = action.defaultCombo
        }
        return map
    }

    public func combo(for action: HotKeyAction) -> KeyCombo? {
        shortcuts[action]
    }
}
