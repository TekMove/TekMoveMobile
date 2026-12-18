import Foundation

nonisolated enum AssignmentTexts {
    static func detail(_ assignment: Assignment) -> String {
        let round = assignment.round
        let rank = assignment.rank ?? 1
        return switch assignment.kind {
        case .initialWishes:
            "C’est votre vœu n° \(rank)."
        case .newWishes:
            "Vous l’avez obtenue au tour \(round), grâce à de nouveaux vœux (vœu n° \(rank) de ce tour)."
        case .remainingSeats:
            "Vous l’avez obtenue au tour \(round), lors de la répartition sur les places restantes."
        case .eliminatedStudents:
            "Vous l’avez obtenue au tour \(round), sur une place restée libre après l’affectation des autres étudiants."
        }
    }

    static func introduction(_ assignment: Assignment?) -> String {
        guard let assignment else {
            return "Vos vœux sont examinés dans l’ordre. Voici pourquoi chacun n’a pas été obtenu."
        }
        guard assignment.kind == .initialWishes else {
            return
                "Aucun de vos vœux n’a pu être retenu au tour 1. Voici pourquoi, tour par tour, jusqu’à votre affectation au tour \(assignment.round)."
        }
        let rank = assignment.rank ?? 1
        let previous: String
        switch rank {
        case 1:
            return "Vous avez obtenu votre premier vœu : les vœux suivants n’ont pas eu besoin d’être examinés."
        case 2: previous = "le vœu n° 1 n’a pas été obtenu"
        case 3: previous = "les vœux n° 1 et 2 n’ont pas été obtenus"
        default: previous = "les vœux n° 1 à \(rank - 1) n’ont pas été obtenus"
        }
        return
            "Vos vœux sont examinés dans l’ordre. Voici pourquoi \(previous), et pourquoi le vœu n° \(rank) l’a été."
    }

    static func skippedRounds(_ result: MyAssignment) -> String? {
        let skipped = result.skippedRounds
        guard let assignment = result.assignment, let first = skipped.first, let last = skipped.last else { return nil }
        let rounds =
            switch skipped.count {
            case 1: "au tour \(first)"
            case 2: "aux tours \(first) et \(last)"
            default: "aux tours \(first) à \(last)"
            }
        if assignment.kind == .eliminatedStudents {
            return "Comme vous n’atteignez pas un seuil éliminatoire, vous n’avez pas participé \(rounds)."
        }
        return
            "\(rounds.prefix(1).uppercased())\(rounds.dropFirst()), aucune université ayant encore des places ne correspondait à votre profil : vous n’avez pas eu de nouveaux vœux."
    }

    static func explanation(_ wish: WishResult, in kind: RoundKind) -> String? {
        if kind.isPlacement {
            return wish.reasons.isEmpty
                ? "Vous remplissez les conditions d’accès de cette université."
                : "Conditions d’accès de cette université que vous ne remplissez pas :"
        }
        return switch wish.outcome {
        case .obtained: "Vous remplissiez les conditions et votre score vous plaçait parmi les candidats retenus."
        case .notNeeded: "Vous aviez déjà obtenu un vœu mieux classé : celui-ci n’a pas été examiné."
        case .notObtained: nil
        }
    }

    static func scoreComparison(_ wish: WishResult, score: Double?) -> String? {
        guard let score, let cutoff = wish.cutoffScore,
            wish.outcome == .obtained || wish.reasons.contains(where: \.isExplainedByScore)
        else { return nil }
        return
            "Score du dernier candidat retenu : \(Formatters.decimal(cutoff)). Votre score : \(Formatters.decimal(score))."
    }
}

nonisolated extension RoundKind {
    var title: String {
        switch self {
        case .initialWishes: "vos vœux"
        case .newWishes: "nouveaux vœux"
        case .remainingSeats: "répartition sur les places restantes"
        case .eliminatedStudents: "placement après un seuil éliminatoire"
        }
    }

    var explanation: String {
        switch self {
        case .initialWishes:
            "Vos vœux sont examinés dans l’ordre où vous les avez classés."
        case .newWishes:
            "Sans affectation à l’issue du tour précédent, de nouveaux vœux ont été formulés parmi les universités qui avaient encore des places et dont vous remplissiez les conditions d’accès."
        case .remainingSeats:
            "Aucune université dont vous remplissez les conditions d’accès n’avait encore de place. Les étudiants restants reçoivent, dans l’ordre de leur score, la place libre dont les conditions d’accès sont les plus proches de leur profil."
        case .eliminatedStudents:
            "Vous n’atteignez pas un seuil éliminatoire fixé par les règles d’affectation : aucun vœu ne pouvait vous être attribué. Vous passez donc après tous les autres étudiants : une place restée libre vous a été attribuée, dans l’université dont vous remplissez le plus de conditions d’accès."
        }
    }
}

nonisolated extension WishOutcome {
    var label: String {
        switch self {
        case .obtained: "Obtenu"
        case .notObtained: "Non obtenu"
        case .notNeeded: "Non examiné"
        }
    }
}

nonisolated extension WishReason {
    var label: String {
        switch self {
        case .gpaBelowMinimum: "Votre GPA est inférieur au minimum demandé par l’université."
        case .englishBelowMinimum: "Votre niveau d’anglais est inférieur au minimum demandé par l’université."
        case .ruleThresholdNotMet: "Vous n’atteignez pas un seuil éliminatoire fixé par les règles d’affectation."
        case .capacityReached:
            "Toutes les places ont été attribuées à des candidats au score plus élevé que le vôtre."
        case .tieBreakLost: "À score égal, la règle de départage a favorisé un autre candidat."
        case .filledInEarlierRound:
            "Les places ont été pourvues par des étudiants qui avaient placé cette université plus haut dans leurs vœux."
        }
    }
}
