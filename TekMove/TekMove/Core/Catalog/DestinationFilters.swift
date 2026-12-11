import Foundation

nonisolated struct DestinationFilters: Equatable, Sendable {
    static let budgetOptions = [800, 1000, 1200, 1500, 2000, 2500]

    var search = ""
    var continent: Continent?
    var country: String?
    var language: String?
    var maxEnglishTier = 0
    var maxMonthlyCost = 0

    var activeCount: Int {
        [
            !search.trimmingCharacters(in: .whitespaces).isEmpty,
            continent != nil,
            country != nil,
            language != nil,
            maxEnglishTier > 0,
            maxMonthlyCost > 0,
        ].filter { $0 }.count
    }

    var activePanelCount: Int {
        activeCount - (search.trimmingCharacters(in: .whitespaces).isEmpty ? 0 : 1)
    }

    func apply(to universities: [University]) -> [University] {
        let query = Self.normalize(search.trimmingCharacters(in: .whitespaces))
        return universities.filter { university in
            (query.isEmpty
                || Self.normalize(
                    "\(university.name) \(university.city) \(university.countryLabel) \(university.country)"
                ).contains(query))
                && (continent == nil || university.continent == continent)
                && (country == nil || university.countryLabel == country)
                && (language == nil || university.languageLabel == language)
                && (maxEnglishTier == 0 || university.englishTier <= maxEnglishTier)
                && (maxMonthlyCost == 0 || (university.totalMonthlyCost.map { $0 <= Double(maxMonthlyCost) } ?? false))
        }
    }

    static func normalize(_ text: String) -> String {
        text.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: Formatters.locale)
    }

    static func distinctSorted(_ values: [String]) -> [String] {
        Array(Set(values)).sorted { $0.compare($1, locale: Formatters.locale) == .orderedAscending }
    }

    static func sortedByName(_ universities: [University]) -> [University] {
        universities.sorted { $0.name.compare($1.name, locale: Formatters.locale) == .orderedAscending }
    }
}
