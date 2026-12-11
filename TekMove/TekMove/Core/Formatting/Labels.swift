import Foundation

nonisolated extension Continent {
    var label: String {
        switch self {
        case .europe: "Europe"
        case .asia: "Asie"
        case .africa: "Afrique"
        case .northAmerica: "Amérique du Nord"
        case .southAmerica: "Amérique du Sud"
        case .oceania: "Océanie"
        }
    }
}

nonisolated extension SourceField {
    var label: String {
        switch self {
        case .identity: "identité"
        case .coordinates: "coordonnées"
        case .description: "descriptif"
        case .costOfLiving: "coût de la vie"
        }
    }
}

nonisolated enum Labels {
    static let schoolName = "ECCSYS"
    static let schoolFullName = "École Continentale du Code et des Systèmes"
    static let fictiveNotice = "Projet pédagogique : partenariats fictifs"

    private static let languages: [String: String] = [
        "DE": "Allemand",
        "EN": "Anglais",
        "ES": "Espagnol",
        "FR": "Français",
        "IT": "Italien",
        "PT": "Portugais",
    ]

    private static let countries: [String: String] = [
        "Argentina": "Argentine", "Australia": "Australie", "Austria": "Autriche", "Belgium": "Belgique",
        "Brazil": "Brésil", "Canada": "Canada", "Chile": "Chili", "China": "Chine", "Colombia": "Colombie",
        "Czech Republic": "République tchèque", "Denmark": "Danemark", "Egypt": "Égypte", "Estonia": "Estonie",
        "Finland": "Finlande", "France": "France", "Germany": "Allemagne", "Greece": "Grèce",
        "Hong Kong": "Hong Kong", "Hungary": "Hongrie", "India": "Inde", "Indonesia": "Indonésie",
        "Ireland": "Irlande", "Israel": "Israël", "Italy": "Italie", "Japan": "Japon", "Lebanon": "Liban",
        "Malaysia": "Malaisie", "Mexico": "Mexique", "Morocco": "Maroc", "Netherlands": "Pays-Bas",
        "New Zealand": "Nouvelle-Zélande", "Norway": "Norvège", "Peru": "Pérou", "Poland": "Pologne",
        "Portugal": "Portugal", "Senegal": "Sénégal", "Singapore": "Singapour", "South Africa": "Afrique du Sud",
        "South Korea": "Corée du Sud", "Spain": "Espagne", "Sweden": "Suède", "Switzerland": "Suisse",
        "Taiwan": "Taïwan", "Thailand": "Thaïlande", "United Kingdom": "Royaume-Uni",
        "United States": "États-Unis", "Vietnam": "Viêt Nam",
    ]

    private static let nativeCriteria: [String: String] = [
        "GPA": "GPA (moyenne sur 4)",
        "TOEIC": "Score TOEIC",
        "IELTS": "Score IELTS",
    ]

    private static let namedCriteria: [String: String] = [
        "Associative Skill": "Vie associative (sur 5)"
    ]

    static func language(_ code: String) -> String {
        languages[code] ?? code
    }

    static func country(_ name: String) -> String {
        countries[name] ?? name
    }

    static func criterion(_ criterion: Criterion) -> String {
        if let key = criterion.nativeKey, let label = nativeCriteria[key] { return label }
        return namedCriteria[criterion.name] ?? criterion.name
    }

    static func criterionValue(_ value: CriterionValue) -> String {
        if value.criterion.dataType == .boolean { return value.value == 0 ? "Non" : "Oui" }
        return Formatters.decimal(value.value)
    }
}
