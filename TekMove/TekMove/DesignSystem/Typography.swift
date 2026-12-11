import CoreText
import SwiftUI
import UIKit

nonisolated enum FontName {
    static let headingBold = "Montserrat-Bold"
    static let headingSemiBold = "Montserrat-SemiBold"
    static let regular = "Inter-Regular"
    static let medium = "Inter-Medium"
    static let semiBold = "Inter-SemiBold"
    static let all = [headingBold, headingSemiBold, regular, medium, semiBold]
}

enum AppFont {
    static let largeTitle = Font.custom(FontName.headingBold, size: 30, relativeTo: .largeTitle)
    static let title = Font.custom(FontName.headingBold, size: 24, relativeTo: .title)
    static let title3 = Font.custom(FontName.headingSemiBold, size: 20, relativeTo: .title3)
    static let headline = Font.custom(FontName.semiBold, size: 17, relativeTo: .headline)
    static let body = Font.custom(FontName.regular, size: 17, relativeTo: .body)
    static let bodyMedium = Font.custom(FontName.medium, size: 17, relativeTo: .body)
    static let callout = Font.custom(FontName.regular, size: 16, relativeTo: .callout)
    static let subheadline = Font.custom(FontName.regular, size: 15, relativeTo: .subheadline)
    static let subheadlineSemiBold = Font.custom(FontName.semiBold, size: 15, relativeTo: .subheadline)
    static let footnote = Font.custom(FontName.regular, size: 14, relativeTo: .footnote)
    static let badge = Font.custom(FontName.semiBold, size: 13, relativeTo: .caption)
}

enum FontRegistrar {
    static func registerBundledFonts(bundle: Bundle = .main) {
        let urls = bundle.urls(forResourcesWithExtension: "ttf", subdirectory: nil) ?? []
        for url in urls {
            CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
        }
    }

    static func styleNavigationBars() {
        let appearance = UINavigationBarAppearance()
        appearance.configureWithDefaultBackground()
        let navy = UIColor(Palette.navy)
        if let large = UIFont(name: FontName.headingBold, size: 30) {
            appearance.largeTitleTextAttributes = [
                .font: UIFontMetrics(forTextStyle: .largeTitle).scaledFont(for: large),
                .foregroundColor: navy,
            ]
        }
        if let inline = UIFont(name: FontName.headingSemiBold, size: 17) {
            appearance.titleTextAttributes = [
                .font: UIFontMetrics(forTextStyle: .headline).scaledFont(for: inline),
                .foregroundColor: navy,
            ]
        }
        UINavigationBar.appearance().standardAppearance = appearance
        UINavigationBar.appearance().compactAppearance = appearance
        UINavigationBar.appearance().scrollEdgeAppearance = appearance
    }
}
