import SwiftUI

struct DestinationDetailView: View {
    let university: University

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                header
                photos
                presentation
                modules
                costOfLiving
                conditions
                practicalInfo
                sources
                FictiveNotice()
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 20)
        }
        .background(Palette.background)
        .navigationTitle(university.name)
        .navigationBarTitleDisplayMode(.inline)
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(university.name)
                .font(AppFont.largeTitle)
                .foregroundStyle(Palette.navy)
                .accessibilityAddTraits(.isHeader)
            Text("\(university.locationLabel) · \(university.continent.label)")
                .font(AppFont.callout)
                .foregroundStyle(Palette.textSecondary)
        }
    }

    @ViewBuilder
    private var photos: some View {
        if let photos = university.photos, !photos.isEmpty {
            VStack(spacing: 16) {
                ForEach(Array(photos.enumerated()), id: \.element.id) { index, photo in
                    PhotoCard(photo: photo, title: index == 0 ? "Le campus" : "La ville")
                }
            }
        }
    }

    private var presentation: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeading(title: "Présentation")
            Text(university.description)
                .font(AppFont.body)
                .foregroundStyle(Palette.text)
                .fixedSize(horizontal: false, vertical: true)
            InfoRow(label: "Langue des cours pour les étudiants en échange", value: university.languageLabel)
        }
    }

    @ViewBuilder
    private var modules: some View {
        let modules = university.sortedModules
        if !modules.isEmpty {
            VStack(alignment: .leading, spacing: 12) {
                SectionHeading(title: "Modules proposés", showsFictionBadge: true)
                Text("Modules ouverts aux étudiants en échange, \(university.totalCredits) crédits ECTS au total.")
                    .font(AppFont.subheadline)
                    .foregroundStyle(Palette.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                ForEach(modules) { module in
                    ModuleCard(module: module)
                }
            }
        }
    }

    private var costOfLiving: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeading(title: "Coût de la vie")
            Text("Estimation mensuelle pour une personne, en euros.")
                .font(AppFont.subheadline)
                .foregroundStyle(Palette.textSecondary)
            Card {
                InfoRow(label: "Logement (loyer et charges)", value: Self.euros(university.costAccommodation))
                Divider()
                InfoRow(label: "Alimentation", value: Self.euros(university.costFood))
                Divider()
                InfoRow(label: "Transport (abonnement mensuel)", value: Self.euros(university.costTransport))
                Divider().overlay(Palette.borderControl)
                InfoRow(label: "Total par mois", value: Self.euros(university.totalMonthlyCost))
            }
        }
    }

    private var conditions: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeading(title: "Conditions d’accès", showsFictionBadge: true)
            Card {
                InfoRow(label: "Places", value: "\(university.placesAvailable)")
                Divider()
                InfoRow(label: "GPA minimum", value: "\(Formatters.decimal(university.minGpa)) sur 4")
                Divider()
                InfoRow(label: "Niveau d’anglais minimum", value: university.englishLevelLabel)
            }
        }
    }

    private var practicalInfo: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeading(title: "Infos pratiques", showsFictionBadge: true)
            Card {
                InfoRow(label: "Durée du séjour", value: "\(university.durationMonths) mois")
                Divider()
                InfoRow(
                    label: "Période",
                    value:
                        "Du \(Formatters.longDate(university.periodStart)) au \(Formatters.longDate(university.periodEnd))"
                )
                Divider()
                InfoRow(label: "Frais de scolarité", value: university.feesLabel)
            }
        }
    }

    @ViewBuilder
    private var sources: some View {
        if let sources = university.sources, !sources.isEmpty {
            VStack(alignment: .leading, spacing: 12) {
                SectionHeading(title: "Sources")
                ForEach(sources, id: \.url) { source in
                    VStack(alignment: .leading, spacing: 2) {
                        Link(destination: source.url) {
                            Text(source.title)
                                .font(AppFont.bodyMedium)
                                .foregroundStyle(Palette.primaryText)
                                .underline()
                                .multilineTextAlignment(.leading)
                                .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                        }
                        .accessibilityHint("Ouvre la source dans le navigateur.")
                        Text(
                            "\(source.fields.map(\.label).joined(separator: ", ")), consulté le \(Formatters.accessedDate(source.accessedAt))"
                        )
                        .font(AppFont.footnote)
                        .foregroundStyle(Palette.textSecondary)
                    }
                }
            }
        }
    }

    private static func euros(_ amount: Double?) -> String {
        amount.map(Formatters.euros) ?? "Non renseigné"
    }
}

struct PhotoCard: View {
    let photo: UniversityPhoto
    let title: String

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(title)
                .font(AppFont.subheadlineSemiBold)
                .foregroundStyle(Palette.text)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .accessibilityAddTraits(.isHeader)
            Palette.surface
                .aspectRatio(16 / 9, contentMode: .fit)
                .overlay {
                    AsyncImage(url: photo.displayURL) { phase in
                        switch phase {
                        case .success(let image):
                            image.resizable().scaledToFill()
                        case .failure:
                            Text("Photo indisponible hors connexion")
                                .font(AppFont.subheadline)
                                .foregroundStyle(Palette.textSubtle)
                        default:
                            ProgressView().tint(Palette.navy)
                        }
                    }
                }
                .clipped()
                .accessibilityElement()
                .accessibilityLabel(photo.alt)
                .accessibilityAddTraits(.isImage)
            credit
        }
        .background(Palette.background)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(Palette.borderDecorative))
    }

    private var credit: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Photo : \(photo.authorLabel), \(photo.licenseLabel), via Wikimedia Commons")
                .font(AppFont.footnote)
                .foregroundStyle(Palette.onNavy)
                .fixedSize(horizontal: false, vertical: true)
            HStack(spacing: 16) {
                if let licenseURL = photo.licenseURL {
                    creditLink("Voir la licence", url: licenseURL)
                }
                creditLink("Voir la source", url: photo.sourceURL)
            }
        }
        .padding(.horizontal, 12)
        .padding(.top, 8)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Palette.navy)
    }

    private func creditLink(_ title: String, url: URL) -> some View {
        Link(destination: url) {
            Text(title)
                .font(AppFont.footnote)
                .foregroundStyle(Palette.accentOnNavy)
                .underline()
                .frame(minHeight: 44)
        }
        .accessibilityHint("Ouvre la page dans le navigateur.")
    }
}

struct ModuleCard: View {
    let module: UniversityModule

    var body: some View {
        Card {
            Text(module.name)
                .font(AppFont.headline)
                .foregroundStyle(Palette.text)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            Text("Code \(module.code), \(module.credits) crédits ECTS")
                .font(AppFont.subheadline)
                .foregroundStyle(Palette.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
            Text(module.description)
                .font(AppFont.body)
                .foregroundStyle(Palette.text)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}
