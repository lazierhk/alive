import AppKit

enum AddAppPicker {
    static func pick(completion: @escaping (WatchedApp?) -> Void) {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.application]
        panel.allowsMultipleSelection = false
        panel.directoryURL = URL(fileURLWithPath: "/Applications")
        panel.title = "Select an application to watch"
        panel.prompt = "Add"

        panel.begin { response in
            guard response == .OK, let url = panel.url else {
                completion(nil)
                return
            }
            let bundle = Bundle(url: url)
            let bundleID = bundle?.bundleIdentifier ?? url.deletingPathExtension().lastPathComponent
            let name = url.deletingPathExtension().lastPathComponent
            let app = WatchedApp(bundleID: bundleID, name: name)
            completion(app)
        }
    }
}
