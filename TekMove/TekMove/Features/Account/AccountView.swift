import SwiftUI

struct AccountView: View {
    @Environment(SessionStore.self) private var session

    var body: some View {
        NavigationStack {
            Group {
                switch session.state {
                case .unknown:
                    LoadingStateView(label: "Vérification de votre session…")
                case .signedOut:
                    LoginView()
                case .signedIn(let user) where user.role == .student:
                    ProfileView(user: user)
                case .signedIn:
                    AdminNotice()
                }
            }
            .background(Palette.background)
            .navigationTitle("Mon espace")
        }
    }
}

private struct AdminNotice: View {
    @Environment(SessionStore.self) private var session

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text(
                    "L’application mobile est réservée aux étudiants. L’administration des règles et des simulations se fait sur le site web."
                )
                .font(AppFont.body)
                .foregroundStyle(Palette.text)
                Button("Se déconnecter") {
                    Task { await session.logout() }
                }
                .buttonStyle(.secondary)
            }
            .padding(16)
        }
    }
}
