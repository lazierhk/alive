import AppKit

enum LaunchError: Error {
    case appNotFound(String)
    case launchFailed(Error)
}

final class AppLauncher {
    func launch(bundleID: String, completion: @escaping (Result<Void, LaunchError>) -> Void) {
        guard let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: bundleID) else {
            completion(.failure(.appNotFound(bundleID)))
            return
        }
        let config = NSWorkspace.OpenConfiguration()
        config.activates = false
        NSWorkspace.shared.openApplication(at: url, configuration: config) { _, error in
            DispatchQueue.main.async {
                if let error {
                    completion(.failure(.launchFailed(error)))
                } else {
                    completion(.success(()))
                }
            }
        }
    }
}
