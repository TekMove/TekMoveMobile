import SwiftUI

struct FiltersSheet: View {
    @Binding var filters: DestinationFilters
    let universities: [University]
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text("Filtrer les destinations")
                    .font(AppFont.title)
                    .foregroundStyle(Palette.navy)
                    .accessibilityAddTraits(.isHeader)

                FilterMenu(
                    title: "Continent",
                    selection: $filters.continent,
                    options: [(nil, "Tous les continents")] + Continent.allCases.map { ($0, $0.label) }
                )
                FilterMenu(
                    title: "Pays",
                    selection: $filters.country,
                    options: [(nil, "Tous les pays")] + countries.map { ($0, $0) }
                )
                FilterMenu(
                    title: "Langue des cours",
                    selection: $filters.language,
                    options: [(nil, "Toutes les langues")] + languages.map { ($0, $0) }
                )
                FilterMenu(
                    title: "Niveau d’anglais requis",
                    hint: "Choisissez votre niveau : seules les destinations accessibles restent affichées.",
                    selection: $filters.maxEnglishTier,
                    options: [(0, "Tous les niveaux")] + EnglishTier.all.map { ($0.tier, $0.label) }
                )
                FilterMenu(
                    title: "Coût de la vie mensuel",
                    selection: $filters.maxMonthlyCost,
                    options: [(0, "Sans limite")]
                        + DestinationFilters.budgetOptions.map {
                            ($0, "Au plus \(Formatters.euros(Double($0))) par mois")
                        }
                )

                Button(showButtonTitle) { dismiss() }
                    .buttonStyle(.primary)
                    .accessibilityIdentifier("filters.show")
                if filters.activePanelCount > 0 {
                    Button("Réinitialiser les filtres (\(filters.activePanelCount))") {
                        filters = DestinationFilters(search: filters.search)
                    }
                    .buttonStyle(.secondary)
                }
            }
            .padding(20)
        }
        .background(Palette.background)
        .presentationDragIndicator(.visible)
        .onChange(of: filters.continent) {
            if let country = filters.country, !countries.contains(country) {
                filters.country = nil
            }
        }
    }

    private var showButtonTitle: String {
        let count = filters.apply(to: universities).count
        return count == 0 ? "Aucune destination : modifiez les filtres" : "Afficher \(CatalogView.resultLabel(count))"
    }

    private var countries: [String] {
        let scope =
            filters.continent.map { continent in universities.filter { $0.continent == continent } } ?? universities
        return DestinationFilters.distinctSorted(scope.map(\.countryLabel))
    }

    private var languages: [String] {
        DestinationFilters.distinctSorted(universities.map(\.languageLabel))
    }
}

private struct FilterMenu<Value: Hashable>: View {
    let title: String
    var hint: String?
    @Binding var selection: Value
    let options: [(value: Value, label: String)]

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(AppFont.headline)
                .foregroundStyle(Palette.text)
                .accessibilityHidden(true)
            if let hint {
                Text(hint)
                    .font(AppFont.subheadline)
                    .foregroundStyle(Palette.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityHidden(true)
            }
            Menu {
                Picker(title, selection: $selection) {
                    ForEach(options, id: \.value) { option in
                        Text(option.label).tag(option.value)
                    }
                }
            } label: {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text(selectedLabel)
                        .font(AppFont.body)
                        .foregroundStyle(Palette.text)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Image(systemName: "chevron.up.chevron.down")
                        .foregroundStyle(Palette.textSecondary)
                        .accessibilityHidden(true)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 12)
                .frame(minHeight: 48)
                .background(Palette.background, in: RoundedRectangle(cornerRadius: 8))
                .overlay(RoundedRectangle(cornerRadius: 8).strokeBorder(Palette.borderControl))
            }
            .accessibilityLabel(title)
            .accessibilityValue(selectedLabel)
            .accessibilityHint(hint ?? "")
        }
    }

    private var selectedLabel: String {
        options.first { $0.value == selection }?.label ?? ""
    }
}
