import SwiftUI

enum AppTab: Hashable {
    case destinations
}

struct RootView: View {
    @State private var selection = AppTab.destinations

    var body: some View {
        TabView(selection: $selection) {
            Tab("Destinations", systemImage: "globe.europe.africa", value: AppTab.destinations) {
                CatalogView()
            }
        }
        .tint(Palette.primary)
        .font(AppFont.body)
        .foregroundStyle(Palette.text)
        .preferredColorScheme(.light)
    }
}
