import AppKit
import SwiftUI

final class ManagerWindow: NSWindowController {
    convenience init(model: AppModel) {
        let view = ManagerView(model: model)
        let hosting = NSHostingController(rootView: view)
        let window = NSWindow(contentViewController: hosting)
        window.title = "Alive — Watched Applications"
        window.styleMask = [.titled, .closable, .resizable, .miniaturizable]
        window.setContentSize(NSSize(width: 600, height: 380))
        window.center()
        self.init(window: window)
    }

    func show() {
        showWindow(nil)
        NSApp.activate(ignoringOtherApps: true)
        window?.makeKeyAndOrderFront(nil)
    }
}
