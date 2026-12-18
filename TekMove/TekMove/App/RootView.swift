import SwiftUI

enum AppTab: Hashable {
    case destinations
    case account
}

struct RootView: View {
    @Environment(SessionStore.self) private var session
    @Environment(WishesStore.self) private var wishes
    @Environment(AssignmentStore.self) private var assignment
    @State private var selection = AppTab.destinations

    var body: some View {
        TabView(selection: $selection) {
            Tab("Destinations", systemImage: "globe.europe.africa", value: AppTab.destinations) {
                CatalogView()
            }
            Tab("Mon espace", systemImage: "person.crop.circle", value: AppTab.account) {
                AccountView()
            }
        }
        .tint(Palette.primary)
        .font(AppFont.body)
        .foregroundStyle(Palette.text)
        .preferredColorScheme(.light)
        .task { await session.restore() }
        .onChange(of: session.user) {
            wishes.reset()
            assignment.reset()
        }
    }
}
