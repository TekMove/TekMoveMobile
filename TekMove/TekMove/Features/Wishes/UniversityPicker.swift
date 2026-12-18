import SwiftUI

struct UniversityPicker: View {
    let rank: Int
    let excluded: Set<String>
    let onSelect: (WishChoice) -> Void
    @Environment(CatalogStore.self) private var catalog
    @Environment(\.dismiss) private var dismiss
    @State private var query = ""

    var body: some View {
        NavigationStack {
            content
                .navigationTitle("Vœu \(rank)")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Annuler") { dismiss() }
                    }
                }
        }
        .task {
            if catalog.universities.isEmpty { await catalog.load() }
        }
    }

    @ViewBuilder
    private var content: some View {
        if catalog.universities.isEmpty, let error = catalog.error {
            ErrorStateView(title: "Destinations indisponibles", message: error.userMessage) {
                Task { await catalog.load() }
            }
        } else if catalog.universities.isEmpty {
            LoadingStateView(label: "Chargement des destinations…")
        } else {
            List(results) { university in
                Button {
                    onSelect(WishChoice(university))
                    dismiss()
                } label: {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(university.name)
                            .font(AppFont.headline)
                            .foregroundStyle(Palette.navy)
                        Text(university.locationLabel)
                            .font(AppFont.subheadline)
                            .foregroundStyle(Palette.textSecondary)
                        Text(
                            "GPA minimum \(Formatters.decimal(university.minGpa)) sur 4 · Anglais : \(university.englishLevelLabel)"
                        )
                        .font(AppFont.subheadline)
                        .foregroundStyle(Palette.text)
                    }
                    .padding(.vertical, 4)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .contentShape(Rectangle())
                }
                .accessibilityHint("Choisit cette université pour le vœu \(rank).")
            }
            .listStyle(.plain)
            .searchable(text: $query, prompt: "Rechercher une université")
            .overlay {
                if results.isEmpty {
                    Text("Aucune université ne correspond à votre recherche.")
                        .font(AppFont.body)
                        .foregroundStyle(Palette.textSecondary)
                        .multilineTextAlignment(.center)
                        .padding(24)
                }
            }
        }
    }

    private var results: [University] {
        let available = catalog.universities.filter { !excluded.contains($0.id) }
        let trimmed = query.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return available }
        return available.filter {
            $0.name.localizedStandardContains(trimmed) || $0.city.localizedStandardContains(trimmed)
                || $0.countryLabel.localizedStandardContains(trimmed)
        }
    }
}
