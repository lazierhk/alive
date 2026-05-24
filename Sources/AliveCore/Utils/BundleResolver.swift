import AppKit

final class BundleResolver {
    static let shared = BundleResolver()

    private var iconCache: [String: NSImage] = [:]

    func appURL(for bundleID: String) -> URL? {
        NSWorkspace.shared.urlForApplication(withBundleIdentifier: bundleID)
    }

    func appName(for bundleID: String) -> String {
        guard let url = appURL(for: bundleID) else { return bundleID }
        return (url.deletingPathExtension().lastPathComponent)
    }

    func icon(for bundleID: String) -> NSImage {
        if let cached = iconCache[bundleID] { return cached }
        let icon: NSImage
        if let url = appURL(for: bundleID) {
            icon = NSWorkspace.shared.icon(forFile: url.path)
        } else {
            icon = NSImage(systemSymbolName: "app.dashed", accessibilityDescription: nil)
                ?? NSImage()
        }
        iconCache[bundleID] = icon
        return icon
    }

    func clearCache() {
        iconCache = [:]
    }
}
