import SwiftUI
import AppKit

struct AboutView: View {
    var body: some View {
        VStack(spacing: 16) {
            if let icon = NSImage(named: "AppIcon") {
                Image(nsImage: icon)
                    .resizable()
                    .frame(width: 80, height: 80)
            }
            Text("Alive").font(.title).fontWeight(.bold)
            Text("Version 1.0.0")
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Divider()
            Text("Keeps your apps alive.\nAuto-restarts watched apps when they quit.")
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
                .font(.callout)
        }
        .padding(30)
        .frame(width: 280)
    }
}

final class AboutWindow: NSWindowController {
    convenience init() {
        let hosting = NSHostingController(rootView: AboutView())
        let window = NSWindow(contentViewController: hosting)
        window.title = "About Alive"
        window.styleMask = [.titled, .closable]
        window.setContentSize(NSSize(width: 280, height: 240))
        window.center()
        self.init(window: window)
    }

    func show() {
        showWindow(nil)
        NSApp.activate(ignoringOtherApps: true)
        window?.makeKeyAndOrderFront(nil)
    }
}
