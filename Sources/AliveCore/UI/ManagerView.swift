import SwiftUI
import AppKit

struct ManagerView: View {
    @ObservedObject var model: AppModel
    @State private var selection: UUID? = nil

    var body: some View {
        VStack(spacing: 0) {
            Table(model.store.apps, selection: $selection) {
                TableColumn("") { app in
                    Image(nsImage: BundleResolver.shared.icon(for: app.bundleID))
                        .resizable()
                        .frame(width: 20, height: 20)
                }
                .width(24)

                TableColumn("Name") { app in
                    Text(app.name).lineLimit(1)
                }
                .width(min: 120, ideal: 160)

                TableColumn("Bundle ID") { app in
                    Text(app.bundleID)
                        .font(.system(.caption, design: .monospaced))
                        .foregroundStyle(.secondary)
                }
                .width(min: 180, ideal: 220)

                TableColumn("Restarts") { app in
                    let count = model.engineState.appStates[app.bundleID]?.backoff.retryCount ?? 0
                    Text("\(count)")
                        .foregroundStyle(count > 0 ? .orange : .secondary)
                }
                .width(60)

                TableColumn("Status") { app in
                    statusText(for: app)
                }
                .width(80)

                TableColumn("Enabled") { app in
                    Toggle("", isOn: Binding(
                        get: { app.enabled },
                        set: { _ in model.toggleEnabled(id: app.id) }
                    ))
                    .toggleStyle(.switch)
                    .labelsHidden()
                }
                .width(60)
            }
            .onDrop(of: [.fileURL], isTargeted: nil) { providers in
                handleDrop(providers: providers)
            }

            Divider()

            HStack(spacing: 8) {
                Button(action: { model.pickAndAdd() }) {
                    Image(systemName: "plus")
                }
                .help("Add application")

                Button(action: {
                    if let id = selection { model.removeApp(id: id) }
                }) {
                    Image(systemName: "minus")
                }
                .disabled(selection == nil)
                .help("Remove selected")

                Spacer()

                Text("\(model.store.apps.count) watched")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
        }
        .frame(minWidth: 560, minHeight: 320)
    }

    private func statusText(for app: WatchedApp) -> some View {
        let state = model.engineState.appStates[app.bundleID]
        let text: String
        let color: Color
        if !app.enabled {
            text = "Disabled"; color = .secondary
        } else if state?.backoff.isInCooldown == true {
            text = "Cooldown"; color = .red
        } else if state?.backoff.retryCount ?? 0 > 0 {
            text = "Retrying"; color = .orange
        } else {
            text = "Watching"; color = .green
        }
        return Text(text).foregroundStyle(color)
    }

    private func handleDrop(providers: [NSItemProvider]) -> Bool {
        for provider in providers {
            provider.loadItem(forTypeIdentifier: "public.file-url", options: nil) { item, _ in
                guard let data = item as? Data,
                      let url = URL(dataRepresentation: data, relativeTo: nil),
                      url.pathExtension == "app" else { return }
                let bundle = Bundle(url: url)
                let bundleID = bundle?.bundleIdentifier ?? url.deletingPathExtension().lastPathComponent
                let name = url.deletingPathExtension().lastPathComponent
                let app = WatchedApp(bundleID: bundleID, name: name)
                DispatchQueue.main.async { model.addApp(app) }
            }
        }
        return true
    }
}
