import AppKit
import SwiftUI

struct SettingsView: View {
    @Bindable var settingsStore: SettingsStore
    let controller: AppController

    @State private var conflictWarning: String?
    @State private var hasScreenPermission = ScreenCaptureService.hasPermission()

    var body: some View {
        TabView {
            generalTab
                .tabItem { Label("General", systemImage: "gearshape") }

            shortcutsTab
                .tabItem { Label("Shortcuts", systemImage: "keyboard") }

            permissionsTab
                .tabItem { Label("Permissions", systemImage: "lock.shield") }

            aboutTab
                .tabItem { Label("About", systemImage: "info.circle") }
        }
        .padding(16)
        .frame(width: 520, height: 390)
        .onAppear {
            hasScreenPermission = ScreenCaptureService.hasPermission()
        }
    }

    private var generalTab: some View {
        Form {
            Section("Output") {
                HStack {
                    TextField("Save folder", text: $settingsStore.settings.saveDirectoryPath)
                    Button("Choose…") {
                        chooseSaveFolder()
                    }
                }

                Picker("Format", selection: $settingsStore.settings.exportFormat) {
                    ForEach(ExportImageFormat.allCases) { format in
                        Text(format.label).tag(format)
                    }
                }
                .pickerStyle(.segmented)

                if settingsStore.settings.exportFormat == .jpeg {
                    HStack {
                        Text("JPEG Quality")
                        Slider(value: $settingsStore.settings.jpegQuality, in: 0.4...1.0, step: 0.02)
                        Text("\(Int((settingsStore.settings.jpegQuality * 100).rounded()))%")
                            .monospacedDigit()
                            .frame(width: 40)
                    }
                }

                Toggle("Copy screenshot to clipboard on save", isOn: $settingsStore.settings.autoCopyOnSave)
            }

            Section("Capture & Whiteboard") {
                Toggle("Open Whiteboard automatically after capture", isOn: $settingsStore.settings.autoOpenWhiteboard)

                Picker("Countdown", selection: $settingsStore.settings.countdownSeconds) {
                    Text("Off").tag(0)
                    Text("3 seconds").tag(3)
                    Text("5 seconds").tag(5)
                }

                Picker("Default blank background", selection: $settingsStore.settings.defaultBlankBackground) {
                    ForEach(WhiteboardBackground.allCases.filter { $0 != .image }) { bg in
                        Text(bg.label).tag(bg)
                    }
                }

                Picker("Output monitor", selection: Binding<UInt32?>(
                    get: { settingsStore.settings.targetDisplayID },
                    set: { settingsStore.settings.targetDisplayID = $0 }
                )) {
                    Text("Auto (Under Cursor)").tag(UInt32?.none)
                    ForEach(controller.monitors) { monitor in
                        Text(monitor.displayLabel).tag(Optional(monitor.displayID))
                    }
                }

                Toggle("Play shutter sound", isOn: $settingsStore.settings.playShutterSound)
            }
        }
        .formStyle(.grouped)
    }

    private var shortcutsTab: some View {
        VStack(alignment: .leading, spacing: 12) {
            Form {
                Section("Global Shortcuts") {
                    ForEach(HotKeyAction.allCases) { action in
                        HStack {
                            Text(action.label)
                            Spacer()
                            ShortcutRecorderView(combo: settingsStore.settings.combo(for: action)) { newCombo in
                                if let newCombo,
                                   let conflict = settingsStore.conflictingAction(for: newCombo, excluding: action) {
                                    conflictWarning = "\(newCombo.displayString) is already used by \(conflict.label)."
                                } else {
                                    conflictWarning = nil
                                    settingsStore.setShortcut(newCombo, for: action)
                                    controller.syncHotKeys()
                                }
                            }
                        }
                    }
                }

                Section("Whiteboard Editor Tools") {
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 6) {
                        ForEach(DrawingTool.allCases) { tool in
                            HStack(spacing: 4) {
                                Text(tool.shortcutKey)
                                    .font(.caption.monospaced().bold())
                                    .padding(.horizontal, 5)
                                    .padding(.vertical, 2)
                                    .background(.quaternary, in: RoundedRectangle(cornerRadius: 4))
                                Text(tool.label)
                                    .font(.caption)
                                Spacer()
                            }
                        }
                    }
                }
            }
            .formStyle(.grouped)

            HStack {
                if let conflictWarning {
                    Label(conflictWarning, systemImage: "exclamationmark.triangle.fill")
                        .font(.caption)
                        .foregroundStyle(.orange)
                }
                Spacer()
                Button("Reset to Defaults") {
                    conflictWarning = nil
                    settingsStore.resetShortcuts()
                    controller.syncHotKeys()
                }
            }
            .padding(.horizontal, 8)
        }
    }

    private var permissionsTab: some View {
        Form {
            Section("Screen Recording") {
                HStack {
                    Image(systemName: hasScreenPermission ? "checkmark.circle.fill" : "exclamationmark.circle.fill")
                        .foregroundStyle(hasScreenPermission ? .green : .orange)
                    Text(hasScreenPermission ? "Permission granted" : "Permission required to capture screen")
                    Spacer()
                    Button("Refresh") {
                        hasScreenPermission = ScreenCaptureService.hasPermission()
                    }
                }

                HStack {
                    Button("Request Permission") {
                        hasScreenPermission = ScreenCaptureService.requestPermission()
                    }
                    Button("Open System Settings") {
                        ScreenCaptureService.openPermissionSettings()
                    }
                }
            }

            Section("Shortcuts Note") {
                Text("Global shortcuts use Carbon hotkeys and do not require Accessibility permission.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .formStyle(.grouped)
    }

    private var aboutTab: some View {
        VStack(spacing: 14) {
            if let icon = NSApp.applicationIconImage {
                Image(nsImage: icon)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 72, height: 72)
            }
            Text(AppInfo.name)
                .font(.title2.bold())
            Text("Version \(AppInfo.version) (Build \(AppInfo.buildNumber))")
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Link(AppInfo.repositoryURLString, destination: AppInfo.repositoryURL)
                .font(.callout)
            Text("Lightweight macOS menu bar screenshot & vector whiteboard tool.")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func chooseSaveFolder() {
        let panel = NSOpenPanel()
        panel.canChooseDirectories = true
        panel.canChooseFiles = false
        panel.canCreateDirectories = true
        panel.directoryURL = URL(fileURLWithPath: settingsStore.settings.saveDirectoryPath, isDirectory: true)
        if panel.runModal() == .OK, let url = panel.url {
            settingsStore.settings.saveDirectoryPath = url.path
            settingsStore.refreshRecentFiles()
        }
    }
}
