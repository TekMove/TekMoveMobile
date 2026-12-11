import Foundation
import Testing

@testable import TekMove

final class FakeCatalog: CatalogFetching {
    var result: Result<[University], APIError>

    init(_ result: Result<[University], APIError>) {
        self.result = result
    }

    func fetchUniversities() async throws -> [University] {
        try result.get()
    }
}

@MainActor
struct CatalogStoreTests {
    @Test func loadsSortsAndCachesTheCatalog() async throws {
        let cache = CatalogCache(directory: Fixtures.temporaryDirectory())
        let store = CatalogStore(
            fetcher: FakeCatalog(.success([Fixtures.university(name: "Zurich"), Fixtures.university(name: "Aalto")])),
            cache: cache
        )
        await store.load()
        #expect(store.universities.map(\.name) == ["Aalto", "Zurich"])
        #expect(store.error == nil)
        #expect(!store.isShowingCachedData)
        #expect(cache.load()?.universities.count == 2)
    }

    @Test func showsTheCachedCatalogWhenOffline() async throws {
        let cache = CatalogCache(directory: Fixtures.temporaryDirectory())
        let savedAt = Date(timeIntervalSince1970: 1_000_000)
        try cache.save([Fixtures.university(name: "Aalto")], at: savedAt)
        let store = CatalogStore(fetcher: FakeCatalog(.failure(.unreachable)), cache: cache)
        await store.load()
        #expect(store.universities.map(\.name) == ["Aalto"])
        #expect(store.error == .unreachable)
        #expect(store.isShowingCachedData)
        #expect(store.savedAt == savedAt)
    }

    @Test func reportsAnErrorWhenOfflineWithoutCache() async {
        let store = CatalogStore(
            fetcher: FakeCatalog(.failure(.unreachable)),
            cache: CatalogCache(directory: Fixtures.temporaryDirectory())
        )
        await store.load()
        #expect(store.universities.isEmpty)
        #expect(store.error == .unreachable)
        #expect(!store.isShowingCachedData)
    }

    @Test func recoversOnceTheServerIsBack() async {
        let fetcher = FakeCatalog(.failure(.unreachable))
        let store = CatalogStore(fetcher: fetcher, cache: CatalogCache(directory: Fixtures.temporaryDirectory()))
        await store.load()
        fetcher.result = .success([Fixtures.university(name: "Aalto")])
        await store.load()
        #expect(store.error == nil)
        #expect(store.universities.count == 1)
    }

    @Test func clearsTheCache() throws {
        let cache = CatalogCache(directory: Fixtures.temporaryDirectory())
        try cache.save([Fixtures.university()])
        cache.clear()
        #expect(cache.load() == nil)
    }
}
