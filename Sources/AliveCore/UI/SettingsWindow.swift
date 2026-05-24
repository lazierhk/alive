import SwiftUI
import AppKit

struct SettingsView: View {
    @State private var gracePeriod: Double = AppSettings.shared.defaultGracePeriod
    @State private var maxRetries: Int = AppSettings.shared.defaultMaxRetries
    @State private var launchAtLogin: Bool = LaunchAtLoginService.isEnabled

    var body: some View {
        Form {
            Section("Defaults for new applications") {
                LabeledContent("Grace period (seconds)") {
                    TextField("", value: $gracePeriod, format: .number)
                        .frame(width: 80)
                        .onChange(of: gracePeriod) { _, v in AppSettings.shared.defaultGracePeriod = v }
                }
                LabeledContent("Max retries before cooldown") {
                    TextField("", value: $maxRetries, format: .number)
                        .frame(width: 80)
                        .onChange(of: maxRetries) { _, v in AppSettings.shared.defaultMaxRetries = v }
                }
            }

            Section("Startup") {
                Toggle("Launch Alive at login", isOn: $launchAtLogin)
                    .onChange(of: launchAtLogin) { _, v in LaunchAtLoginService.setEnabled(v) }
            }
        }
        .formStyle(.grouped)
        .padding()
        .frame(width: 380)
    }
}

final class SettingsWindow: NSWindowController {
    convenience init() {
        let hosting = NSHostingController(rootView: SettingsView())
        let window = NSWindow(contentViewController: hosting)
        window.title = "Alive — Settings"
        window.styleMask = [.titled, .closable]
        window.setContentSize(NSSize(width: 380, height: 220))
        window.center()
        self.init(window: window)
    }

    func show() {
        showWindow(nil)
        NSApp.activate(ignoringOtherApps: true)
        window?.makeKeyAndOrderFront(nil)
    }
}
