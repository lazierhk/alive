import Foundation

final class RestartLogger {
    static let shared = RestartLogger()

    private let maxBytes = 5 * 1024 * 1024
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()
    private var fileHandle: FileHandle?

    private var logURL: URL {
        let support = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        let dir = support.appendingPathComponent("Alive", isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir.appendingPathComponent("restart.log")
    }

    func append(_ entry: RestartLogEntry) {
        guard let line = try? encoder.encode(entry),
              var lineStr = String(data: line, encoding: .utf8) else { return }
        lineStr += "\n"
        let data = Data(lineStr.utf8)

        rotateIfNeeded()

        if !FileManager.default.fileExists(atPath: logURL.path) {
            FileManager.default.createFile(atPath: logURL.path, contents: nil)
        }

        if fileHandle == nil {
            fileHandle = try? FileHandle(forWritingTo: logURL)
        }
        fileHandle?.seekToEndOfFile()
        fileHandle?.write(data)
    }

    func recentEntries(limit: Int = 200) -> [RestartLogEntry] {
        guard let data = try? Data(contentsOf: logURL) else { return [] }
        let lines = String(data: data, encoding: .utf8)?
            .components(separatedBy: "\n")
            .filter { !$0.isEmpty } ?? []
        return lines.suffix(limit).compactMap { line in
            guard let d = line.data(using: .utf8) else { return nil }
            return try? decoder.decode(RestartLogEntry.self, from: d)
        }.reversed()
    }

    func clear() {
        fileHandle?.closeFile()
        fileHandle = nil
        try? FileManager.default.removeItem(at: logURL)
    }

    private func rotateIfNeeded() {
        guard let attrs = try? FileManager.default.attributesOfItem(atPath: logURL.path),
              let size = attrs[.size] as? Int, size > maxBytes else { return }
        fileHandle?.closeFile()
        fileHandle = nil
        let backup = logURL.deletingPathExtension().appendingPathExtension("1.log")
        try? FileManager.default.removeItem(at: backup)
        try? FileManager.default.moveItem(at: logURL, to: backup)
    }
}
