import AppKit
import SwiftUI

@main
struct TinyBoardApp: App {
    @State private var controller = AppController()

    init() {
        NSApplication.shared.setActivationPolicy(.accessory)
    }

    var body: some Scene {
        MenuBarExtra("TinyBoard", systemImage: "pencil.and.outline") {
            MenuBarContentView(controller: controller)
        }
        .menuBarExtraStyle(.menu)

        Settings {
            SettingsView(settingsStore: controller.settingsStore, controller: controller)
        }
    }
}
