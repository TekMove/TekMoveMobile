import SwiftUI

@main
struct TekMoveApp: App {
    @State private var catalog: CatalogStore
    @State private var session: SessionStore

    init() {
        FontRegistrar.registerBundledFonts()
        FontRegistrar.styleNavigationBars()
        let cache = CatalogCache()
        if ProcessInfo.processInfo.arguments.contains("-reset-state") {
            cache.clear()
            HTTPCookieStorage.shared.removeCookies(since: .distantPast)
        }
        let client = APIClient()
        _catalog = State(initialValue: CatalogStore(fetcher: client, cache: cache))
        _session = State(initialValue: SessionStore(service: client))
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(catalog)
                .environment(session)
        }
    }
}
