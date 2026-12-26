import Foundation
import Observation

@MainActor
@Observable
public final class SettingsStore {
    public var settings: AppSettings {
        didSet {
            save()
        }
    }

    public var recentFiles: [URL] = []

    private let defaults: UserDefaults
    private let storageKey = "com.tinyboard.settings.v1"

    public init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        if let data = defaults.data(forKey: storageKey),
           let decoded = try? JSONDecoder().decode(AppSettings.self, from: data) {
            self.settings = decoded
        } else {
            self.settings = AppSettings()
        }
        refreshRecentFiles()
    }

    public func save() {
        guard let encoded = try? JSONEncoder().encode(settings) else { return }
        defaults.set(encoded, forKey: storageKey)
    }

    public func setShortcut(_ combo: KeyCombo?, for action: HotKeyAction) {
        if let combo, !combo.isEmpty {
            settings.shortcuts[action] = combo
        } else {
            settings.shortcuts.removeValue(forKey: action)
        }
    }

    public func resetShortcuts() {
        settings.shortcuts = AppSettings.defaultShortcuts
    }

    public func conflictingAction(for combo: KeyCombo, excluding target: HotKeyAction) -> HotKeyAction? {
        for (action, existing) in settings.shortcuts where action != target {
            if existing == combo {
                return action
            }
        }
        return nil
    }

    public func ensureSaveDirectory() throws -> URL {
        let url = URL(fileURLWithPath: settings.saveDirectoryPath, isDirectory: true)
        try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        return url
    }

    public func recordSavedFile(_ url: URL) {
        recentFiles.removeAll { $0.path == url.path }
        recentFiles.insert(url, at: 0)
        if recentFiles.count > 10 {
            recentFiles.removeLast(recentFiles.count - 10)
        }
    }

    public func refreshRecentFiles() {
        let dir = URL(fileURLWithPath: settings.saveDirectoryPath, isDirectory: true)
        guard let urls = try? FileManager.default.contentsOfDirectory(
            at: dir,
            includingPropertiesForKeys: [.creationDateKey],
            options: [.skipsHiddenFiles]
        ) else {
            recentFiles = []
            return
        }
        let imageURLs = urls.filter {
            let ext = $0.pathExtension.lowercased()
            return ext == "png" || ext == "jpg" || ext == "jpeg"
        }
        let sorted = imageURLs.sorted { lhs, rhs in
            let d1 = (try? lhs.resourceValues(forKeys: [.creationDateKey]).creationDate) ?? .distantPast
            let d2 = (try? rhs.resourceValues(forKeys: [.creationDateKey]).creationDate) ?? .distantPast
            return d1 > d2
        }
        recentFiles = Array(sorted.prefix(10))
    }
}
