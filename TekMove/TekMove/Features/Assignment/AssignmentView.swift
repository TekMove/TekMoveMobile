import SwiftUI

struct AssignmentView: View {
    @Environment(AssignmentStore.self) private var store
    @Environment(SessionStore.self) private var session
    @Environment(CatalogStore.self) private var catalog

    var body: some View {
        Group {
            switch store.phase {
            case .loading:
                LoadingStateView(label: "Chargement de votre résultat…")
            case .failed(let error):
                ErrorStateView(title: "Résultat indisponible", message: error.userMessage) {
                    Task { await load() }
                }
            case .loaded(let result):
                ScrollView {
                    VStack(alignment: .leading, spacing: 28) {
                        if result.status == .notPublished {
                            notPublished
                        } else {
                            summary(result)
                            if !result.wishes.isEmpty { explanation(result) }
                        }
                    }
                    .padding(16)
                }
                .refreshable { await load() }
            }
        }
        .background(Palette.background)
        .navigationTitle("Mon résultat")
        .navigationBarTitleDisplayMode(.inline)
        .task { await load() }
        .task {
            if catalog.universities.isEmpty { await catalog.load() }
        }
    }

    private var notPublished: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeading(title: "Les résultats ne sont pas encore publiés")
            BodyText(
                "D’ici là, vous pouvez encore modifier vos vœux. Après la publication, votre résultat est expliqué ici, vœu par vœu."
            )
            NavigationLink("Voir mes vœux") { WishesView() }
                .buttonStyle(.secondary)
        }
    }

    private func summary(_ result: MyAssignment) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeading(title: result.assignment == nil ? "Aucune affectation" : "Votre affectation")
            Card {
                if let assignment = result.assignment {
                    Text(assignment.university.name)
                        .font(AppFont.title)
                        .foregroundStyle(Palette.navy)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityIdentifier("assignment.university")
                    BodyText(WishChoice(assignment.university).locationLabel)
                    BodyText(AssignmentTexts.detail(assignment))
                } else {
                    BodyText("Aucun de vos vœux n’a pu être retenu.")
                }
                if let score = result.score {
                    Divider()
                    InfoRow(label: "Votre score", value: Formatters.decimal(score))
                }
                if let publishedAt = result.publishedAt {
                    Divider()
                    InfoRow(label: "Publié le", value: Formatters.longDateTime(publishedAt))
                }
            }
            if let assignment = result.assignment, let university = catalog.university(id: assignment.university.id) {
                NavigationLink("Voir la fiche de l’université") { DestinationDetailView(university: university) }
                    .buttonStyle(.secondary)
            }
        }
    }

    private func explanation(_ result: MyAssignment) -> some View {
        VStack(alignment: .leading, spacing: 20) {
            VStack(alignment: .leading, spacing: 8) {
                SectionHeading(title: "Explication, vœu par vœu")
                BodyText(AssignmentTexts.introduction(result.assignment))
                if let skipped = AssignmentTexts.skippedRounds(result) {
                    BodyText(skipped)
                }
            }
            ForEach(result.rounds) { round in
                VStack(alignment: .leading, spacing: 12) {
                    SectionHeading(title: "Tour \(round.number) : \(round.kind.title)")
                    BodyText(round.kind.explanation)
                    ForEach(round.wishes) { wish in
                        WishResultCard(wish: wish, kind: round.kind, score: result.score)
                    }
                }
            }
        }
    }

    private func load() async {
        await store.load()
        if case .failed(let error) = store.phase, error.status == 401 {
            await session.logout()
        }
    }
}

private struct BodyText: View {
    let text: String

    init(_ text: String) {
        self.text = text
    }

    var body: some View {
        Text(text)
            .font(AppFont.body)
            .foregroundStyle(Palette.text)
            .fixedSize(horizontal: false, vertical: true)
    }
}

private struct WishResultCard: View {
    let wish: WishResult
    let kind: RoundKind
    let score: Double?

    var body: some View {
        Card {
            Text("\(kind.isPlacement ? "Place attribuée" : "Vœu n° \(wish.rank)") : \(wish.university.name)")
                .font(AppFont.headline)
                .foregroundStyle(Palette.navy)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            Label(wish.outcome.label, systemImage: symbol)
                .font(AppFont.bodyMedium)
                .foregroundStyle(color)
            if let explanation = AssignmentTexts.explanation(wish, in: kind) {
                BodyText(explanation)
            }
            ForEach(wish.reasons, id: \.self) { reason in
                BodyText(reason.label)
            }
            if let comparison = AssignmentTexts.scoreComparison(wish, score: score) {
                Text(comparison)
                    .font(AppFont.subheadline)
                    .foregroundStyle(Palette.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private var symbol: String {
        switch wish.outcome {
        case .obtained: "checkmark.circle.fill"
        case .notObtained: "xmark.circle.fill"
        case .notNeeded: "minus.circle.fill"
        }
    }

    private var color: Color {
        switch wish.outcome {
        case .obtained: Palette.success
        case .notObtained: Palette.error
        case .notNeeded: Palette.textSecondary
        }
    }
}
