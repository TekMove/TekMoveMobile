import Foundation
import Testing

@testable import TekMove

final class FakeWishes: WishesService {
    var current: Result<MyWishes, APIError> = .success(MyWishes(locked: false, wishes: []))
    var replaceResult: Result<MyWishes, APIError>?
    private(set) var sentIds: [String]?

    func wishes() async throws -> MyWishes { try current.get() }

    func replaceWishes(universityIds: [String]) async throws -> MyWishes {
        sentIds = universityIds
        if let replaceResult { return try replaceResult.get() }
        return Fixtures.myWishes(ids: universityIds)
    }
}

@MainActor
struct WishesStoreTests {
    private func choice(_ index: Int) -> WishChoice {
        WishChoice(Fixtures.summary(id: "u\(index)", name: "Université \(index)"))
    }

    private func filledStore(_ service: FakeWishes) -> WishesStore {
        let store = WishesStore(service: service)
        for index in 0..<WishesStore.wishCount {
            store.choose(choice(index + 1), at: index)
        }
        return store
    }

    @Test func loadsTheSavedWishesInRankOrder() async {
        let service = FakeWishes()
        service.current = .success(Fixtures.myWishes(ids: ["u3", "u1", "u2", "u5", "u4"], shuffled: true))
        let store = WishesStore(service: service)
        await store.load()
        #expect(store.phase == .loaded)
        #expect(store.choices.map { $0?.id } == ["u3", "u1", "u2", "u5", "u4"])
        #expect(!store.hasChanges)
    }

    @Test func sendsTheFiveWishesWithTheirRank() async {
        let service = FakeWishes()
        let store = filledStore(service)
        await store.load()
        for index in 0..<WishesStore.wishCount { store.choose(choice(index + 1), at: index) }
        store.move(from: 0, by: 1)
        await store.save()
        #expect(service.sentIds == ["u2", "u1", "u3", "u4", "u5"])
        #expect(store.savedAt != nil)
        #expect(store.saveError == nil)
        #expect(!store.hasChanges)
    }

    @Test func refusesToSaveIncompleteWishes() async {
        let service = FakeWishes()
        let store = WishesStore(service: service)
        await store.load()
        store.choose(choice(1), at: 0)
        await store.save()
        #expect(service.sentIds == nil)
        #expect(store.errors.keys.sorted() == [1, 2, 3, 4])
        #expect(store.errors[1] == "Choisissez une université pour le vœu 2.")
        #expect(store.saveError != nil)
    }

    @Test func choosingAnAlreadyChosenUniversitySwapsTheTwoWishes() async {
        let store = filledStore(FakeWishes())
        store.choose(choice(1), at: 3)
        #expect(store.choices.map { $0?.id } == ["u4", "u2", "u3", "u1", "u5"])
        #expect(WishesValidation.errors(for: store.choices).isEmpty)
    }

    @Test func removesAndMovesWithinBounds() async {
        let store = filledStore(FakeWishes())
        store.move(from: 0, by: -1)
        store.move(from: 4, by: 1)
        #expect(store.choices.map { $0?.id } == ["u1", "u2", "u3", "u4", "u5"])
        store.remove(at: 2)
        #expect(store.choices[2] == nil)
    }

    @Test func reportsADuplicateUniversity() {
        let duplicate = WishChoice(Fixtures.summary(id: "u1", name: "Université 1"))
        let errors = WishesValidation.errors(for: [duplicate, duplicate, nil, nil, nil])
        #expect(errors[1] == "Université 1 est déjà choisie dans un autre vœu. Choisissez une autre université.")
        #expect(errors[0] == nil)
    }

    @Test func locksTheWishesWhenResultsArePublished() async {
        let service = FakeWishes()
        service.current = .success(
            MyWishes(locked: true, wishes: Fixtures.myWishes(ids: ["u1", "u2", "u3", "u4", "u5"]).wishes))
        let store = WishesStore(service: service)
        await store.load()
        #expect(store.locked)
        store.remove(at: 0)
        store.move(from: 0, by: 1)
        #expect(store.choices.map { $0?.id } == ["u1", "u2", "u3", "u4", "u5"])
        await store.save()
        #expect(service.sentIds == nil)
    }

    @Test func locksTheFormWhenTheServerRefusesWithAConflict() async {
        let service = FakeWishes()
        service.replaceResult = .failure(.http(status: 409, detail: "Wishes are locked"))
        let store = filledStore(service)
        await store.save()
        #expect(store.locked)
        #expect(store.saveError == "Les résultats viennent d’être publiés : vos vœux ne peuvent plus être modifiés.")
    }

    @Test func keepsTheDraftWhenTheServerIsUnreachable() async {
        let service = FakeWishes()
        service.replaceResult = .failure(.unreachable)
        let store = filledStore(service)
        await store.save()
        #expect(store.hasChanges)
        #expect(store.saveError?.hasPrefix("Vos vœux n’ont pas été enregistrés.") == true)
    }

    @Test func reportsAFailedLoad() async {
        let service = FakeWishes()
        service.current = .failure(.http(status: 401, detail: "Unauthorized"))
        let store = WishesStore(service: service)
        await store.load()
        #expect(store.phase == .failed(.http(status: 401, detail: "Unauthorized")))
    }

    @Test func resetForgetsThePreviousStudent() async {
        let store = filledStore(FakeWishes())
        store.reset()
        #expect(store.phase == .idle)
        #expect(store.choices.allSatisfy { $0 == nil })
        #expect(!store.hasChanges)
    }
}
