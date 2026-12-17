import Foundation
import Observation

protocol WishesService {
    func wishes() async throws -> MyWishes
    func replaceWishes(universityIds: [String]) async throws -> MyWishes
}

private nonisolated struct WishBody: Encodable, Sendable {
    let universityId: String
    let rank: Int
}

private nonisolated struct WishesBody: Encodable, Sendable {
    let wishes: [WishBody]
}

extension APIClient: WishesService {
    func wishes() async throws -> MyWishes {
        try await get("/me/wishes")
    }

    func replaceWishes(universityIds: [String]) async throws -> MyWishes {
        let body = WishesBody(
            wishes: universityIds.enumerated().map { WishBody(universityId: $0.element, rank: $0.offset + 1) })
        return try await put("/me/wishes", body: body)
    }
}

nonisolated enum WishesValidation {
    static func errors(for choices: [WishChoice?]) -> [Int: String] {
        var errors: [Int: String] = [:]
        var seen = Set<String>()
        for (index, choice) in choices.enumerated() {
            guard let choice else {
                errors[index] = "Choisissez une université pour le vœu \(index + 1)."
                continue
            }
            if !seen.insert(choice.id).inserted {
                errors[index] = "\(choice.name) est déjà choisie dans un autre vœu. Choisissez une autre université."
            }
        }
        return errors
    }
}

@Observable
final class WishesStore {
    static let wishCount = 5

    enum Phase: Equatable {
        case idle
        case loading
        case loaded
        case failed(APIError)
    }

    private(set) var phase = Phase.idle
    private(set) var choices: [WishChoice?] = Array(repeating: nil, count: wishCount)
    private(set) var locked = false
    private(set) var isSaving = false
    private(set) var errors: [Int: String] = [:]
    private(set) var saveError: String?
    private(set) var savedAt: Date?
    private var savedChoices: [WishChoice?] = Array(repeating: nil, count: wishCount)
    private let service: any WishesService

    init(service: any WishesService) {
        self.service = service
    }

    var hasChanges: Bool { choices != savedChoices }

    var chosenIds: Set<String> { Set(choices.compactMap { $0?.id }) }

    func reset() {
        phase = .idle
        choices = Array(repeating: nil, count: Self.wishCount)
        savedChoices = choices
        locked = false
        errors = [:]
        saveError = nil
        savedAt = nil
    }

    func load() async {
        if phase != .loaded { phase = .loading }
        do {
            apply(try await service.wishes())
            phase = .loaded
        } catch {
            phase = .failed(error as? APIError ?? .unreachable)
        }
    }

    func choose(_ choice: WishChoice, at index: Int) {
        guard !locked, choices.indices.contains(index) else { return }
        if let previous = choices.firstIndex(where: { $0?.id == choice.id }), previous != index {
            choices[previous] = choices[index]
        }
        choices[index] = choice
        clearFeedback()
    }

    func remove(at index: Int) {
        guard !locked, choices.indices.contains(index) else { return }
        choices[index] = nil
        clearFeedback()
    }

    func move(from index: Int, by offset: Int) {
        let target = index + offset
        guard !locked, choices.indices.contains(index), choices.indices.contains(target) else { return }
        choices.swapAt(index, target)
        clearFeedback()
    }

    func save() async {
        guard !locked else { return }
        errors = WishesValidation.errors(for: choices)
        guard errors.isEmpty else {
            saveError = "Vos vœux n’ont pas été enregistrés : complétez les \(Self.wishCount) vœux."
            return
        }
        isSaving = true
        defer { isSaving = false }
        do {
            apply(try await service.replaceWishes(universityIds: choices.compactMap { $0?.id }))
            savedAt = .now
            saveError = nil
        } catch let error as APIError {
            if error.status == 409 {
                locked = true
                saveError = "Les résultats viennent d’être publiés : vos vœux ne peuvent plus être modifiés."
            } else {
                saveError = "Vos vœux n’ont pas été enregistrés. \(error.userMessage)"
            }
            if error.status == 401 { phase = .failed(error) }
        } catch {
            saveError = "Vos vœux n’ont pas été enregistrés. \(APIError.unreachable.userMessage)"
        }
    }

    private func apply(_ response: MyWishes) {
        var loaded: [WishChoice?] = Array(repeating: nil, count: Self.wishCount)
        for wish in response.wishes where (1...Self.wishCount).contains(wish.rank) {
            loaded[wish.rank - 1] = WishChoice(wish.university)
        }
        choices = loaded
        savedChoices = loaded
        locked = response.locked
        errors = [:]
    }

    private func clearFeedback() {
        errors = [:]
        saveError = nil
        savedAt = nil
    }
}
