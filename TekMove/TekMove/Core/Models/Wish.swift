import Foundation

nonisolated struct UniversitySummary: Codable, Hashable, Identifiable, Sendable {
    let id: String
    let name: String
    let city: String
    let country: String
    let continent: Continent
    let minGpa: Double
    let requiredEnglishLevelType: EnglishTest
    let requiredEnglishLevelScore: Double?
}

nonisolated struct Wish: Codable, Hashable, Identifiable, Sendable {
    let id: String
    let universityId: String
    let rank: Int
    let university: UniversitySummary
}

nonisolated struct MyWishes: Codable, Hashable, Sendable {
    let locked: Bool
    let wishes: [Wish]
}

nonisolated struct WishChoice: Hashable, Identifiable, Sendable {
    let id: String
    let name: String
    let city: String
    let country: String

    var locationLabel: String { "\(city), \(Labels.country(country))" }

    init(_ summary: UniversitySummary) {
        id = summary.id
        name = summary.name
        city = summary.city
        country = summary.country
    }

    init(_ university: University) {
        id = university.id
        name = university.name
        city = university.city
        country = university.country
    }
}
