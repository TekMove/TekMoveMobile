import Foundation

nonisolated enum AssignmentStatus: String, Codable, Sendable {
    case notPublished = "NOT_PUBLISHED"
    case assigned = "ASSIGNED"
    case unassigned = "UNASSIGNED"
}

nonisolated enum RoundKind: String, Codable, Sendable {
    case initialWishes = "INITIAL_WISHES"
    case newWishes = "NEW_WISHES"
    case remainingSeats = "REMAINING_SEATS"
    case eliminatedStudents = "ELIMINATED_STUDENTS"

    var isPlacement: Bool { self == .remainingSeats || self == .eliminatedStudents }
}

nonisolated enum WishOutcome: String, Codable, Sendable {
    case obtained = "OBTAINED"
    case notObtained = "NOT_OBTAINED"
    case notNeeded = "NOT_NEEDED"
}

nonisolated enum WishReason: String, Codable, Sendable {
    case gpaBelowMinimum = "GPA_BELOW_MINIMUM"
    case englishBelowMinimum = "ENGLISH_BELOW_MINIMUM"
    case ruleThresholdNotMet = "RULE_THRESHOLD_NOT_MET"
    case capacityReached = "CAPACITY_REACHED"
    case tieBreakLost = "TIE_BREAK_LOST"
    case filledInEarlierRound = "FILLED_IN_EARLIER_ROUND"

    var isExplainedByScore: Bool {
        switch self {
        case .capacityReached, .tieBreakLost, .filledInEarlierRound: true
        case .gpaBelowMinimum, .englishBelowMinimum, .ruleThresholdNotMet: false
        }
    }
}

nonisolated struct Assignment: Codable, Hashable, Sendable {
    let rank: Int?
    let round: Int
    let kind: RoundKind
    let university: UniversitySummary
}

nonisolated struct WishResult: Codable, Hashable, Identifiable, Sendable {
    let round: Int
    let rank: Int
    let university: UniversitySummary
    let outcome: WishOutcome
    let reasons: [WishReason]
    let cutoffScore: Double?

    var id: String { "\(round)-\(rank)" }
}

nonisolated struct AssignmentRound: Hashable, Identifiable, Sendable {
    let number: Int
    let kind: RoundKind
    let wishes: [WishResult]

    var id: Int { number }
}

nonisolated struct MyAssignment: Codable, Hashable, Sendable {
    let status: AssignmentStatus
    let publishedAt: Date?
    let score: Double?
    let assignment: Assignment?
    let wishes: [WishResult]

    var rounds: [AssignmentRound] {
        Dictionary(grouping: wishes, by: \.round)
            .map { number, wishes in
                AssignmentRound(number: number, kind: kind(of: number), wishes: wishes.sorted { $0.rank < $1.rank })
            }
            .sorted { $0.number < $1.number }
    }

    var skippedRounds: [Int] {
        guard let assignment, assignment.round > 2 else { return [] }
        let played = Set(wishes.map(\.round))
        return (2..<assignment.round).filter { !played.contains($0) }
    }

    private func kind(of round: Int) -> RoundKind {
        if let assignment, assignment.round == round { return assignment.kind }
        return round == 1 ? .initialWishes : .newWishes
    }
}
