import Foundation

nonisolated enum Continent: String, Codable, CaseIterable, Hashable, Sendable {
    case europe = "EUROPE"
    case asia = "ASIA"
    case africa = "AFRICA"
    case northAmerica = "NORTH_AMERICA"
    case southAmerica = "SOUTH_AMERICA"
    case oceania = "OCEANIA"
}

nonisolated enum EnglishTest: String, Codable, Hashable, Sendable {
    case toeic = "TOEIC"
    case ielts = "IELTS"
}

nonisolated enum SourceField: String, Codable, Hashable, Sendable {
    case identity = "IDENTITY"
    case coordinates = "COORDINATES"
    case description = "DESCRIPTION"
    case costOfLiving = "COST_OF_LIVING"
}

nonisolated struct UniversityPhoto: Codable, Hashable, Identifiable, Sendable {
    let id: String
    let url: URL
    let alt: String
    let caption: String?
    let license: String?
    let author: String?
    let credit: String?
}

nonisolated struct UniversityModule: Codable, Hashable, Identifiable, Sendable {
    let id: String
    let name: String
    let code: String
    let description: String
    let credits: Int

    enum CodingKeys: String, CodingKey {
        case id, name, code, description
        case credits = "ECTS"
    }
}

nonisolated struct UniversitySource: Codable, Hashable, Sendable {
    let fields: [SourceField]
    let title: String
    let url: URL
    let accessedAt: String
}

nonisolated struct University: Codable, Hashable, Identifiable, Sendable {
    let id: String
    let name: String
    let country: String
    let city: String
    let latitude: Double
    let longitude: Double
    let continent: Continent
    let description: String
    let language: String
    let placesAvailable: Int
    let minGpa: Double
    let requiredEnglishLevelType: EnglishTest
    let requiredEnglishLevelScore: Double?
    let durationMonths: Int
    let periodStart: Date
    let periodEnd: Date
    let fees: Double?
    let costAccommodation: Double?
    let costFood: Double?
    let costTransport: Double?
    let totalMonthlyCost: Double?
    let photos: [UniversityPhoto]?
    let modules: [UniversityModule]?
    let sources: [UniversitySource]?
}
