import Foundation

nonisolated enum Formatters {
    static let locale = Locale(identifier: "fr_FR")

    static func decimal(_ value: Double, maximumFractionDigits: Int = 2) -> String {
        value.formatted(.number.precision(.fractionLength(0...maximumFractionDigits)).locale(locale))
    }

    static func euros(_ amount: Double) -> String {
        amount.formatted(.currency(code: "EUR").precision(.fractionLength(0)).locale(locale))
            .replacingOccurrences(of: "\u{202F}", with: "\u{00A0}")
    }

    static func longDate(_ date: Date) -> String {
        var style = Date.FormatStyle(date: .long, time: .omitted).locale(locale)
        style.timeZone = TimeZone(identifier: "UTC")!
        return date.formatted(style)
    }

    static func longDateTime(_ date: Date, timeZone: TimeZone = .current) -> String {
        var style = Date.FormatStyle(date: .long, time: .shortened).locale(locale)
        style.timeZone = timeZone
        return date.formatted(style)
    }

    static func accessedDate(_ text: String) -> String {
        let day = Date.ParseStrategy(
            format: "\(year: .defaultDigits)-\(month: .twoDigits)-\(day: .twoDigits)",
            locale: locale,
            timeZone: TimeZone(identifier: "UTC")!
        )
        if let date = try? Date(String(text.prefix(10)), strategy: day) {
            return longDate(date)
        }
        return text
    }
}

nonisolated struct EnglishTier: Hashable, Identifiable, Sendable {
    let tier: Int
    let ielts: Double
    let toeic: Double

    var id: Int { tier }

    var label: String {
        "Au plus IELTS \(Formatters.decimal(ielts, maximumFractionDigits: 1)) / TOEIC \(Int(toeic))"
    }

    static let all = [
        EnglishTier(tier: 1, ielts: 5.5, toeic: 700),
        EnglishTier(tier: 2, ielts: 6, toeic: 750),
        EnglishTier(tier: 3, ielts: 6.5, toeic: 800),
        EnglishTier(tier: 4, ielts: 7, toeic: 850),
        EnglishTier(tier: 5, ielts: 7.5, toeic: 900),
    ]
}

nonisolated extension University {
    var countryLabel: String { Labels.country(country) }
    var languageLabel: String { Labels.language(language) }
    var locationLabel: String { "\(city), \(countryLabel)" }

    var englishLevelLabel: String {
        guard let score = requiredEnglishLevelScore else { return "Non exigé" }
        return "\(requiredEnglishLevelType.rawValue) \(Formatters.decimal(score, maximumFractionDigits: 1))"
    }

    var englishTier: Int {
        guard let score = requiredEnglishLevelScore else { return 0 }
        let reached = EnglishTier.all.filter { score >= (requiredEnglishLevelType == .ielts ? $0.ielts : $0.toeic) }
        return reached.last?.tier ?? 0
    }

    var monthlyCostLabel: String {
        guard let totalMonthlyCost else { return "Non renseigné" }
        return "\(Formatters.euros(totalMonthlyCost)) / mois"
    }

    var feesLabel: String {
        guard let fees, fees > 0 else { return "Aucun" }
        return Formatters.euros(fees)
    }

    var sortedModules: [UniversityModule] {
        (modules ?? []).sorted { $0.name.compare($1.name, locale: Formatters.locale) == .orderedAscending }
    }

    var totalCredits: Int {
        (modules ?? []).reduce(0) { $0 + $1.credits }
    }
}

nonisolated extension UniversityPhoto {
    private static let thumbnailWidth = 960

    var displayURL: URL {
        guard url.host() == "commons.wikimedia.org", url.path().hasPrefix("/wiki/Special:FilePath/") else { return url }
        return url.appending(queryItems: [URLQueryItem(name: "width", value: String(Self.thumbnailWidth))])
    }

    var authorLabel: String { author ?? "Auteur inconnu" }
    var licenseLabel: String { license ?? "Licence non précisée" }
    var sourceURL: URL { credit.flatMap(URL.init(string:)) ?? url }

    var licenseURL: URL? {
        guard let license else { return nil }
        switch license {
        case "CC0": return URL(string: "https://creativecommons.org/publicdomain/zero/1.0/deed.fr")
        case "FAL": return URL(string: "https://artlibre.org/licence/lal/")
        case "KOGL Type 1": return URL(string: "https://www.kogl.or.kr/info/licenseTypeEn.do")
        default: break
        }
        let pattern = /^CC (BY(?:-SA)?) (\d\.\d)(?: ([a-z]{2}))?$/
        guard let match = license.wholeMatch(of: pattern) else { return nil }
        let port = match.3.map { "\($0)/" } ?? ""
        return URL(string: "https://creativecommons.org/licenses/\(match.1.lowercased())/\(match.2)/\(port)deed.fr")
    }
}
