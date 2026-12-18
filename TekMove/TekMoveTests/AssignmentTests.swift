import Foundation
import Testing

@testable import TekMove

final class FakeAssignment: AssignmentService {
    var result: Result<MyAssignment, APIError>

    init(_ result: Result<MyAssignment, APIError>) {
        self.result = result
    }

    func assignment() async throws -> MyAssignment { try result.get() }
}

@MainActor
struct AssignmentTests {
    private static let json = """
        {
          "status": "ASSIGNED",
          "publishedAt": "2026-12-18T09:30:00.000Z",
          "score": 7.256,
          "assignment": { "rank": 2, "round": 1, "kind": "INITIAL_WISHES", "university": \(university("u2")) },
          "wishes": [
            { "round": 1, "rank": 3, "university": \(university("u3")), "outcome": "NOT_NEEDED", "reasons": [], "cutoffScore": null },
            { "round": 1, "rank": 1, "university": \(university("u1")), "outcome": "NOT_OBTAINED", "reasons": ["CAPACITY_REACHED"], "cutoffScore": 8.1 },
            { "round": 1, "rank": 2, "university": \(university("u2")), "outcome": "OBTAINED", "reasons": [], "cutoffScore": 6.5 }
          ]
        }
        """

    private static func university(_ id: String) -> String {
        """
        { "id": "\(id)", "name": "Université \(id)", "city": "Lyon", "country": "France", "continent": "EUROPE",
          "minGpa": 3, "requiredEnglishLevelType": "TOEIC", "requiredEnglishLevelScore": 785 }
        """
    }

    private func assignment(_ kind: RoundKind, rank: Int?, round: Int) -> Assignment {
        Assignment(rank: rank, round: round, kind: kind, university: Fixtures.summary(id: "u", name: "Université"))
    }

    private func wish(
        round: Int = 1, rank: Int = 1, _ outcome: WishOutcome, reasons: [WishReason] = [], cutoff: Double? = nil
    ) -> WishResult {
        WishResult(
            round: round, rank: rank, university: Fixtures.summary(id: "u\(rank)", name: "Université \(rank)"),
            outcome: outcome, reasons: reasons, cutoffScore: cutoff)
    }

    private func result(_ assignment: Assignment?, wishes: [WishResult]) -> MyAssignment {
        MyAssignment(
            status: assignment == nil ? .unassigned : .assigned, publishedAt: .now, score: 7, assignment: assignment,
            wishes: wishes)
    }

    @Test func decodesAPublishedResultAndSortsTheWishes() throws {
        let result = try JSONDecoder.api().decode(MyAssignment.self, from: Data(Self.json.utf8))
        #expect(result.status == .assigned)
        #expect(result.assignment?.university.id == "u2")
        #expect(result.publishedAt != nil)
        #expect(result.rounds.count == 1)
        #expect(result.rounds.first?.wishes.map(\.rank) == [1, 2, 3])
        #expect(result.rounds.first?.wishes.first?.reasons == [.capacityReached])
    }

    @Test func decodesAnUnpublishedResult() throws {
        let json = #"{"status":"NOT_PUBLISHED","publishedAt":null,"score":null,"assignment":null,"wishes":[]}"#
        let result = try JSONDecoder.api().decode(MyAssignment.self, from: Data(json.utf8))
        #expect(result.status == .notPublished)
        #expect(result.rounds.isEmpty)
        #expect(AssignmentTexts.skippedRounds(result) == nil)
    }

    @Test func namesEachRoundAfterTheAssignment() {
        let result = result(
            assignment(.remainingSeats, rank: nil, round: 3),
            wishes: [wish(round: 3, .obtained), wish(round: 1, .notObtained), wish(round: 2, .notObtained)])
        #expect(result.rounds.map(\.kind) == [.initialWishes, .newWishes, .remainingSeats])
        #expect(result.skippedRounds.isEmpty)
    }

    @Test func explainsTheRoundsWithoutParticipation() {
        func text(_ kind: RoundKind, round: Int) -> String? {
            AssignmentTexts.skippedRounds(
                result(assignment(kind, rank: nil, round: round), wishes: [wish(round: round, .obtained)]))
        }
        #expect(text(.remainingSeats, round: 2) == nil)
        #expect(text(.remainingSeats, round: 3)?.hasPrefix("Au tour 2, aucune université") == true)
        #expect(text(.remainingSeats, round: 4)?.hasPrefix("Aux tours 2 et 3, ") == true)
        #expect(text(.eliminatedStudents, round: 5)?.hasSuffix("vous n’avez pas participé aux tours 2 à 4.") == true)
    }

    @Test func introducesTheResultAccordingToTheRank() {
        func intro(_ rank: Int) -> String {
            AssignmentTexts.introduction(assignment(.initialWishes, rank: rank, round: 1))
        }
        #expect(intro(1).hasPrefix("Vous avez obtenu votre premier vœu"))
        #expect(intro(2).contains("le vœu n° 1 n’a pas été obtenu"))
        #expect(intro(3).contains("les vœux n° 1 et 2 n’ont pas été obtenus"))
        #expect(intro(5).contains("les vœux n° 1 à 4 n’ont pas été obtenus"))
        #expect(AssignmentTexts.introduction(nil).contains("pourquoi chacun n’a pas été obtenu"))
        #expect(AssignmentTexts.introduction(assignment(.newWishes, rank: 1, round: 2)).hasSuffix("au tour 2."))
    }

    @Test func comparesScoresOnlyWhenTheyExplainTheResult() {
        let refused = wish(.notObtained, reasons: [.capacityReached], cutoff: 8.125)
        #expect(
            AssignmentTexts.scoreComparison(refused, score: 7.5)
                == "Score du dernier candidat retenu : 8,12. Votre score : 7,5.")
        #expect(AssignmentTexts.scoreComparison(refused, score: nil) == nil)
        let ineligible = wish(.notObtained, reasons: [.gpaBelowMinimum], cutoff: 8)
        #expect(AssignmentTexts.scoreComparison(ineligible, score: 7.5) == nil)
        #expect(AssignmentTexts.scoreComparison(wish(.obtained, cutoff: 6), score: 7.5) != nil)
    }

    @Test func explainsAPlacementByTheConditionsNotMet() {
        let placed = wish(.obtained, reasons: [.englishBelowMinimum])
        #expect(
            AssignmentTexts.explanation(placed, in: .remainingSeats)?.hasSuffix("que vous ne remplissez pas :") == true)
        #expect(
            AssignmentTexts.explanation(wish(.obtained), in: .eliminatedStudents)
                == "Vous remplissez les conditions d’accès de cette université.")
        #expect(AssignmentTexts.explanation(wish(.notObtained), in: .initialWishes) == nil)
    }

    @Test func loadsReportsErrorsAndResets() async {
        let expected = result(nil, wishes: [])
        let service = FakeAssignment(.success(expected))
        let store = AssignmentStore(service: service)
        await store.load()
        #expect(store.phase == .loaded(expected))
        service.result = .failure(.unreachable)
        await store.load()
        #expect(store.phase == .failed(.unreachable))
        store.reset()
        #expect(store.phase == .loading)
    }
}
