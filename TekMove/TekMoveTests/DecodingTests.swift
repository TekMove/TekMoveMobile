import Foundation
import Testing

@testable import TekMove

@MainActor
struct DecodingTests {
    @Test func decodesAUniversityFromTheAPI() throws {
        let university = try JSONDecoder.api().decode(University.self, from: Data(Fixtures.universityJSON.utf8))
        #expect(university.name == "Universidade de São Paulo")
        #expect(university.continent == .southAmerica)
        #expect(university.requiredEnglishLevelType == .toeic)
        #expect(university.fees == nil)
        #expect(university.photos?.first?.license == "CC BY-SA 4.0")
        #expect(university.sources?.first?.fields == [.identity, .costOfLiving])
        #expect(university.periodStart == Date(timeIntervalSince1970: 1_819_756_800))
    }

    @Test func decodesTheModulesAndSortsThemInFrenchOrder() throws {
        let university = try JSONDecoder.api().decode(University.self, from: Data(Fixtures.universityJSON.utf8))
        #expect(university.modules?.first?.credits == 6)
        #expect(university.sortedModules.map(\.code) == ["MAC0460", "MAC0219"])
        #expect(university.totalCredits == 11)
    }

    @Test func acceptsAUniversityWithoutModules() throws {
        let json = Fixtures.universityJSON.replacingOccurrences(of: "\"modules\":", with: "\"ignoredModules\":")
        let university = try JSONDecoder.api().decode(University.self, from: Data(json.utf8))
        #expect(university.modules == nil)
        #expect(university.sortedModules.isEmpty)
        #expect(university.totalCredits == 0)
    }

    @Test func decodesTheStudentWishes() throws {
        let response = try JSONDecoder.api().decode(MyWishes.self, from: Data(Fixtures.myWishesJSON.utf8))
        #expect(!response.locked)
        #expect(response.wishes.map(\.rank) == [2, 1])
        let first = try #require(response.wishes.last)
        #expect(first.university.requiredEnglishLevelScore == 785)
        #expect(WishChoice(first.university).locationLabel.hasPrefix("São Paulo, "))
    }

    @Test func survivesAnEncodeDecodeRoundTripForTheCache() throws {
        let university = try JSONDecoder.api().decode(University.self, from: Data(Fixtures.universityJSON.utf8))
        let data = try JSONEncoder.api().encode(university)
        #expect(try JSONDecoder.api().decode(University.self, from: data) == university)
    }

    @Test func rejectsAnUnknownContinent() {
        let json = Fixtures.universityJSON.replacingOccurrences(of: "SOUTH_AMERICA", with: "ANTARCTICA")
        #expect(throws: DecodingError.self) {
            try JSONDecoder.api().decode(University.self, from: Data(json.utf8))
        }
    }
}
