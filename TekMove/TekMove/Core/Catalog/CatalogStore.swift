import Foundation
import Observation

protocol CatalogFetching {
    func fetchUniversities() async throws -> [University]
}

extension APIClient: CatalogFetching {
    func fetchUniversities() async throws -> [University] {
        try await get("/universities")
    }
}

@Observable
final class CatalogStore {
    private(set) var universities: [University] = []
    private(set) var isLoading = false
    private(set) var error: APIError?
    private(set) var savedAt: Date?

    private let fetcher: any CatalogFetching
    private let cache: CatalogCache

    init(fetcher: any CatalogFetching, cache: CatalogCache) {
        self.fetcher = fetcher
        self.cache = cache
    }

    var isShowingCachedData: Bool {
        error != nil && !universities.isEmpty
    }

    func university(id: String) -> University? {
        universities.first { $0.id == id }
    }

    func load() async {
        if universities.isEmpty, let snapshot = cache.load() {
            universities = DestinationFilters.sortedByName(snapshot.universities)
            savedAt = snapshot.savedAt
        }
        isLoading = true
        defer { isLoading = false }
        do {
            let fresh = try await fetcher.fetchUniversities()
            universities = DestinationFilters.sortedByName(fresh)
            error = nil
            let now = Date.now
            try? cache.save(fresh, at: now)
            savedAt = now
        } catch let apiError as APIError {
            error = apiError
        } catch {
            self.error = .unreachable
        }
    }
}
