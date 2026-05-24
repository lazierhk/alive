import SwiftUI
import AppKit

struct LogViewerView: View {
    @State private var entries: [RestartLogEntry] = []
    private let df: DateFormatter = {
        let f = DateFormatter()
        f.dateStyle = .short
        f.timeStyle = .medium
        return f
    }()

    var body: some View {
        VStack(spacing: 0) {
            if entries.isEmpty {
                Text("No restarts logged yet.")
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                List(entries, id: \.timestamp) { entry in
                    HStack(alignment: .top, spacing: 12) {
                        outcomeIcon(entry.outcome)
                        VStack(alignment: .leading, spacing: 2) {
                            HStack {
                                Text(entry.appName).fontWeight(.medium)
                                Spacer()
                                Text(df.string(from: entry.timestamp))
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Text(entry.bundleID)
                                .font(.system(.caption, design: .monospaced))
                                .foregroundStyle(.secondary)
                            if entry.retryCount > 0 {
                                Text("Attempt #\(entry.retryCount)")
                                    .font(.caption2)
                                    .foregroundStyle(.orange)
                            }
                        }
                    }
                    .padding(.vertical, 2)
                }
            }

            Divider()
            HStack {
                Button("Clear Log") {
                    RestartLogger.shared.clear()
                    entries = []
                }
                .foregroundStyle(.red)
                Spacer()
                Button("Refresh") { load() }
            }
            .padding(10)
        }
        .frame(minWidth: 460, minHeight: 300)
        .onAppear { load() }
    }

    private func load() {
        entries = RestartLogger.shared.recentEntries()
    }

    @ViewBuilder
    private func outcomeIcon(_ outcome: RestartLogEntry.Outcome) -> some View {
        switch outcome {
        case .success:
            Image(systemName: "checkmark.circle.fill").foregroundStyle(.green)
        case .failed:
            Image(systemName: "xmark.circle.fill").foregroundStyle(.red)
        case .cooldown:
            Image(systemName: "clock.badge.exclamationmark").foregroundStyle(.orange)
        }
    }
}

final class LogViewerWindow: NSWindowController {
    convenience init() {
        let hosting = NSHostingController(rootView: LogViewerView())
        let window = NSWindow(contentViewController: hosting)
        window.title = "Alive — Restart Log"
        window.styleMask = [.titled, .closable, .resizable]
        window.setContentSize(NSSize(width: 500, height: 360))
        window.center()
        self.init(window: window)
    }

    func show() {
        showWindow(nil)
        NSApp.activate(ignoringOtherApps: true)
        window?.makeKeyAndOrderFront(nil)
    }
}
