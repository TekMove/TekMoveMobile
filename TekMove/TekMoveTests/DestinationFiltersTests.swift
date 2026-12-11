import Testing

@testable import TekMove

@MainActor
struct DestinationFiltersTests {
    let catalog = [
        Fixtures.university(
            name: "Universidade de São Paulo", country: "Brazil", city: "São Paulo", continent: .southAmerica,
            language: "PT", englishType: .toeic, englishScore: 700, monthlyCost: 790),
        Fixtures.university(
            name: "University of Tokyo", country: "Japan", city: "Tokyo", continent: .asia, language: "EN",
            englishType: .ielts, englishScore: 7, monthlyCost: 1500),
        Fixtures.university(
            name: "Université Laval", country: "Canada", city: "Québec", continent: .northAmerica, language: "FR",
            englishScore: nil, monthlyCost: nil),
    ]

    @Test func keepsEverythingWithoutFilters() {
        #expect(DestinationFilters().apply(to: catalog).count == 3)
        #expect(DestinationFilters().activeCount == 0)
    }

    @Test func searchesWithoutAccentsOrCase() {
        let filters = DestinationFilters(search: "sao")
        #expect(filters.apply(to: catalog).map(\.city) == ["São Paulo"])
    }

    @Test func searchesTheFrenchCountryName() {
        #expect(DestinationFilters(search: "japon").apply(to: catalog).map(\.city) == ["Tokyo"])
    }

    @Test func filtersByContinentCountryAndLanguage() {
        #expect(DestinationFilters(continent: .asia).apply(to: catalog).map(\.city) == ["Tokyo"])
        #expect(DestinationFilters(country: "Brésil").apply(to: catalog).map(\.city) == ["São Paulo"])
        #expect(DestinationFilters(language: "Français").apply(to: catalog).map(\.city) == ["Québec"])
    }

    @Test func keepsDestinationsAtOrBelowTheChosenEnglishTier() {
        let cities = DestinationFilters(maxEnglishTier: 1).apply(to: catalog).map(\.city)
        #expect(cities == ["São Paulo", "Québec"])
    }

    @Test func excludesDestinationsWithoutACostWhenABudgetIsSet() {
        let cities = DestinationFilters(maxMonthlyCost: 1500).apply(to: catalog).map(\.city)
        #expect(cities == ["São Paulo", "Tokyo"])
    }

    @Test func countsActiveFiltersSeparatelyFromTheSearch() {
        let filters = DestinationFilters(search: "a", continent: .europe, maxMonthlyCost: 800)
        #expect(filters.activeCount == 3)
        #expect(filters.activePanelCount == 2)
        #expect(DestinationFilters(search: "   ").activeCount == 0)
    }

    @Test func sortsNamesInFrenchOrder() {
        let sorted = DestinationFilters.distinctSorted(["Égypte", "Espagne", "Allemagne", "Espagne"])
        #expect(sorted == ["Allemagne", "Égypte", "Espagne"])
    }
}
