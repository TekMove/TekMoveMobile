import SwiftUI

struct ProfileView: View {
    let user: SessionUser
    @Environment(SessionStore.self) private var session
    @State private var profile: StudentProfile?
    @State private var error: APIError?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(user.name)
                        .font(AppFont.title)
                        .foregroundStyle(Palette.navy)
                        .accessibilityAddTraits(.isHeader)
                    Text("Adresse e-mail : \(user.email)")
                        .font(AppFont.body)
                        .foregroundStyle(Palette.textSecondary)
                }

                VStack(alignment: .leading, spacing: 12) {
                    SectionHeading(title: "Mon dossier de candidature")
                    Text("Ces données, fictives et générées pour le projet, servent au calcul de votre score.")
                        .font(AppFont.subheadline)
                        .foregroundStyle(Palette.textSecondary)
                    dossier
                }

                Text(
                    "Vos vœux et votre résultat sont consultables sur le site web. Ils arrivent bientôt dans l’application."
                )
                .font(AppFont.body)
                .foregroundStyle(Palette.text)

                Button("Se déconnecter") {
                    Task { await session.logout() }
                }
                .buttonStyle(.secondary)
                .accessibilityIdentifier("profile.logout")
            }
            .padding(16)
        }
        .refreshable { await load() }
        .task { await load() }
    }

    @ViewBuilder
    private var dossier: some View {
        if let profile {
            Card {
                ForEach(Array(profile.criterionValues.enumerated()), id: \.element.id) { index, value in
                    if index > 0 { Divider() }
                    InfoRow(label: Labels.criterion(value.criterion), value: Labels.criterionValue(value))
                }
            }
        } else if let error {
            VStack(alignment: .leading, spacing: 12) {
                Text(error.userMessage)
                    .font(AppFont.body)
                    .foregroundStyle(Palette.text)
                Button("Réessayer") { Task { await load() } }
                    .buttonStyle(.secondary)
            }
        } else {
            ProgressView("Chargement de votre dossier…")
                .tint(Palette.navy)
                .font(AppFont.body)
        }
    }

    private func load() async {
        do {
            profile = try await session.loadProfile()
            error = nil
        } catch {
            self.error = error
        }
    }
}
