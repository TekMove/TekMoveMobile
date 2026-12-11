import SwiftUI

@main
struct TekMoveApp: App {
    @State private var catalog: CatalogStore

    init() {
        FontRegistrar.registerBundledFonts()
        FontRegistrar.styleNavigationBars()
        let cache = CatalogCache()
        if ProcessInfo.processInfo.arguments.contains("-reset-state") {
            cache.clear()
        }
        _catalog = State(initialValue: CatalogStore(fetcher: APIClient(), cache: cache))
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(catalog)
        }
    }
}
