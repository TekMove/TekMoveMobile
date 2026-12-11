import Foundation

nonisolated struct CatalogSnapshot: Codable, Sendable {
    let savedAt: Date
    let universities: [University]
}

final class CatalogCache {
    let fileURL: URL
    private let fileManager: FileManager

    init(directory: URL? = nil, fileManager: FileManager = .default) {
        self.fileManager = fileManager
        let base =
            directory
            ?? fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0].appending(path: "TekMove")
        fileURL = base.appending(path: "catalog.json")
    }

    func load() -> CatalogSnapshot? {
        guard let data = try? Data(contentsOf: fileURL) else { return nil }
        return try? JSONDecoder.api().decode(CatalogSnapshot.self, from: data)
    }

    func save(_ universities: [University], at date: Date = .now) throws {
        try fileManager.createDirectory(at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        let data = try JSONEncoder.api().encode(CatalogSnapshot(savedAt: date, universities: universities))
        try data.write(to: fileURL, options: [.atomic, .completeFileProtectionUntilFirstUserAuthentication])
    }

    func clear() {
        try? fileManager.removeItem(at: fileURL)
    }
}
