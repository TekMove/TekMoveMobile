import SwiftUI

struct CatalogView: View {
    @Environment(CatalogStore.self) private var store
    @State private var filters = DestinationFilters()
    @State private var showsFilters = false
    @State private var path: [University] = []

    var body: some View {
        NavigationStack(path: $path) {
            content
                .background(Palette.background)
                .navigationTitle("Destinations")
                .navigationDestination(for: University.self) { university in
                    DestinationDetailView(university: university)
                }
                .sheet(isPresented: $showsFilters) {
                    FiltersSheet(filters: $filters, universities: store.universities)
                }
                .task {
                    if store.savedAt == nil, !store.isLoading {
                        await store.load()
                    }
                }
                .onChange(of: filters) {
                    let count = filters.apply(to: store.universities).count
                    AccessibilityNotification.Announcement(Self.resultLabel(count)).post()
                }
        }
    }

    private var filtersButtonTitle: String {
        let count = filters.activePanelCount
        return count == 0 ? "Filtres" : "Filtres (\(count))"
    }

    @ViewBuilder
    private var content: some View {
        if store.universities.isEmpty {
            if let error = store.error {
                ErrorStateView(
                    title: "Destinations indisponibles",
                    message:
                        "\(error.userMessage) Une fois chargées, les destinations restent consultables hors connexion."
                ) {
                    Task { await store.load() }
                }
            } else {
                LoadingStateView(label: "Chargement des destinations…")
            }
        } else {
            list
        }
    }

    private var list: some View {
        let results = filters.apply(to: store.universities)
        return List {
            Section {
                SearchField(text: $filters.search)
                    .listRowSeparator(.hidden)
                Button {
                    showsFilters = true
                } label: {
                    HStack(spacing: 10) {
                        Image(systemName: "line.3.horizontal.decrease")
                            .accessibilityHidden(true)
                        Text(filtersButtonTitle)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .buttonStyle(.secondary)
                .accessibilityHint("Filtrer par continent, pays, langue, niveau d’anglais ou coût de la vie.")
                .accessibilityIdentifier("catalog.filters")
                .listRowSeparator(.hidden)
                FictiveNotice()
                    .listRowSeparator(.hidden)
                if store.isShowingCachedData, let savedAt = store.savedAt {
                    OfflineBanner(savedAt: savedAt)
                        .listRowSeparator(.hidden)
                }
            }
            Section {
                Text(Self.resultLabel(results.count))
                    .font(AppFont.subheadlineSemiBold)
                    .foregroundStyle(Palette.textSecondary)
                    .accessibilityAddTraits(.isHeader)
                    .listRowSeparator(.hidden)
                if results.isEmpty {
                    EmptyResults { filters = DestinationFilters() }
                        .listRowSeparator(.hidden)
                } else {
                    ForEach(results) { university in
                        Button {
                            path.append(university)
                        } label: {
                            DestinationRow(university: university)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .listStyle(.plain)
        .scrollEdgeEffectHidden(true, for: .bottom)
        .refreshable { await store.load() }
    }

    static func resultLabel(_ count: Int) -> String {
        switch count {
        case 0: "Aucune destination"
        case 1: "1 destination"
        default: "\(count) destinations"
        }
    }
}

private struct SearchField: View {
    @Binding var text: String
    @FocusState private var isFocused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Rechercher une destination")
                .font(AppFont.headline)
                .foregroundStyle(Palette.text)
                .accessibilityHidden(true)
            HStack(alignment: .center, spacing: 8) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(Palette.textSecondary)
                    .accessibilityHidden(true)
                TextField(
                    "", text: $text, prompt: Text("Nom, ville ou pays").foregroundStyle(Palette.textSubtle),
                    axis: .vertical
                )
                .lineLimit(1...3)
                .font(AppFont.body)
                .foregroundStyle(Palette.text)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .submitLabel(.search)
                .focused($isFocused)
                .padding(.vertical, 12)
                .onChange(of: text) {
                    if text.contains("\n") {
                        text = text.replacingOccurrences(of: "\n", with: "")
                        isFocused = false
                    }
                }
                .accessibilityLabel("Rechercher une destination")
                .accessibilityHint("Nom, ville ou pays")
                .accessibilityIdentifier("catalog.search")
                if !text.isEmpty {
                    Button {
                        text = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(Palette.textSecondary)
                            .frame(width: 44, height: 44)
                    }
                    .accessibilityLabel("Effacer la recherche")
                }
            }
            .padding(.leading, 12)
            .frame(minHeight: 48)
            .background(Palette.background, in: RoundedRectangle(cornerRadius: 8))
            .overlay(RoundedRectangle(cornerRadius: 8).strokeBorder(Palette.borderControl))
        }
    }
}

private struct OfflineBanner: View {
    let savedAt: Date

    var body: some View {
        Label {
            Text(
                "Hors connexion : vous consultez les destinations enregistrées le \(savedAt.formatted(Date.FormatStyle(date: .long, time: .shortened).locale(Formatters.locale)))."
            )
            .font(AppFont.subheadline)
            .foregroundStyle(Palette.text)
            .fixedSize(horizontal: false, vertical: true)
        } icon: {
            Image(systemName: "wifi.slash")
                .foregroundStyle(Palette.navy)
                .accessibilityHidden(true)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Palette.surface, in: RoundedRectangle(cornerRadius: 10))
        .overlay(RoundedRectangle(cornerRadius: 10).strokeBorder(Palette.borderDecorative))
        .accessibilityElement(children: .combine)
    }
}

private struct EmptyResults: View {
    let reset: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(
                "Aucune destination ne correspond à votre recherche. Élargissez les filtres ou modifiez le texte recherché."
            )
            .font(AppFont.body)
            .foregroundStyle(Palette.text)
            Button("Effacer la recherche et les filtres", action: reset)
                .buttonStyle(.secondary)
        }
        .padding(.vertical, 8)
    }
}
