import SwiftUI

@main
struct TekMoveApp: App {
    init() {
        FontRegistrar.registerBundledFonts()
        FontRegistrar.styleNavigationBars()
    }

    var body: some Scene {
        WindowGroup {
            VStack(spacing: 24) {
                Logo()
                    .frame(maxWidth: 260)
                FictiveNotice()
            }
            .padding(24)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Palette.background)
            .tint(Palette.primary)
            .preferredColorScheme(.light)
        }
    }
}
