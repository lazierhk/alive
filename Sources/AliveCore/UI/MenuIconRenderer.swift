import AppKit

enum MenuIconRenderer {
    struct StatusSummary {
        let globalEnabled: Bool
        let hasCooldown: Bool
    }

    static func statusBarImage(for summary: StatusSummary) -> NSImage? {
        let symbolName: String
        if !summary.globalEnabled {
            symbolName = "heart.slash"
        } else if summary.hasCooldown {
            symbolName = "exclamationmark.heart"
        } else {
            symbolName = "heart.fill"
        }
        let img = NSImage(systemSymbolName: symbolName, accessibilityDescription: "Alive")
        img?.isTemplate = true
        return img
    }
}
