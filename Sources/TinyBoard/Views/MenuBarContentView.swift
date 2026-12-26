import AppKit
import SwiftUI

struct MenuBarContentView: View {
    let controller: AppController
    @Environment(\.openSettings) private var openSettings

    var body: some View {
        Button {
            Task { await controller.captureRegionFlow() }
        } label: {
            Text(menuTitle("Capture Region", for: .captureRegion))
        }

        Button {
            Task { await controller.captureFullScreenFlow() }
        } label: {
            Text(menuTitle("Capture Full Screen", for: .captureFullScreen))
        }

        Button {
            Task { await controller.captureWindowFlow() }
        } label: {
            Text(menuTitle("Capture Window", for: .captureWindow))
        }

        Divider()

        Button {
            controller.openBlankWhiteboard()
        } label: {
            Text(menuTitle("New Blank Whiteboard", for: .openWhiteboard))
        }

        Divider()

        if !controller.settingsStore.recentFiles.isEmpty {
            Menu("Recent Captures") {
                ForEach(controller.settingsStore.recentFiles.prefix(8), id: \.self) { url in
                    Button(url.lastPathComponent) {
                        controller.openImageFile(url)
                    }
                }
            }
        }

        Button("Open Captures Folder") {
            controller.openSaveDirectory()
        }

        Divider()

        Button("Settings…") {
            NSApp.activate(ignoringOtherApps: true)
            openSettings()
        }
        .keyboardShortcut(",", modifiers: .command)

        Divider()

        Text(AppInfo.versionLabel)
            .font(.caption)
            .foregroundStyle(.secondary)

        Button("GitHub Repository") {
            NSWorkspace.shared.open(AppInfo.repositoryURL)
        }

        Divider()

        Button("Quit TinyBoard") {
            controller.hotKeyManager.stop()
            NSApp.terminate(nil)
        }
        .keyboardShortcut("q", modifiers: .command)
    }

    private func menuTitle(_ base: String, for action: HotKeyAction) -> String {
        if let combo = controller.settingsStore.settings.combo(for: action), !combo.isEmpty {
            return "\(base)  (\(combo.displayString))"
        }
        return base
    }
}
