import Foundation
import Testing

@testable import TekMove

@MainActor
struct FormattingTests {
    @Test(arguments: [
        (EnglishTest.ielts, 5.0, 0),
        (.ielts, 5.5, 1),
        (.ielts, 6.5, 3),
        (.ielts, 8.0, 5),
        (.toeic, 699, 0),
        (.toeic, 785, 2),
        (.toeic, 900, 5),
    ])
    func computesTheEnglishTier(type: EnglishTest, score: Double, tier: Int) {
        #expect(Fixtures.university(englishType: type, englishScore: score).englishTier == tier)
    }

    @Test func treatsAMissingEnglishRequirementAsNotRequired() {
        let university = Fixtures.university(englishScore: nil)
        #expect(university.englishTier == 0)
        #expect(university.englishLevelLabel == "Non exigé")
    }

    @Test func labelsTheEnglishLevelWithAFrenchDecimal() {
        #expect(Fixtures.university(englishType: .ielts, englishScore: 6.5).englishLevelLabel == "IELTS 6,5")
        #expect(Fixtures.university(englishType: .toeic, englishScore: 800).englishLevelLabel == "TOEIC 800")
    }

    @Test func formatsEurosWithoutDecimalsAndWithANonBreakingSpace() {
        #expect(Formatters.euros(1191) == "1\u{00A0}191\u{00A0}€")
    }

    @Test func translatesCountriesAndLanguages() {
        #expect(Labels.country("South Korea") == "Corée du Sud")
        #expect(Labels.country("Atlantis") == "Atlantis")
        #expect(Labels.language("EN") == "Anglais")
    }

    @Test func formatsTheAccessDateOfASource() {
        #expect(Formatters.accessedDate("2026-11-05") == "5 novembre 2026")
        #expect(Formatters.accessedDate("bientôt") == "bientôt")
    }

    @Test func buildsLicenseLinks() throws {
        let decoder = JSONDecoder.api()
        let university = try decoder.decode(University.self, from: Data(Fixtures.universityJSON.utf8))
        let photo = try #require(university.photos?.first)
        #expect(photo.licenseURL?.absoluteString == "https://creativecommons.org/licenses/by-sa/4.0/deed.fr")
        #expect(photo.displayURL.absoluteString.hasSuffix("USP.jpg?width=960"))
        #expect(photo.sourceURL.absoluteString == "https://commons.wikimedia.org/wiki/File:USP.jpg")
    }

    @Test func asksForAResizedPhotoOnlyFromWikimediaCommons() throws {
        let json = Fixtures.universityJSON.replacingOccurrences(
            of: "https://commons.wikimedia.org/wiki/Special:FilePath/USP.jpg",
            with: "https://images.example.org/campus.jpg?token=abc")
        let university = try JSONDecoder.api().decode(University.self, from: Data(json.utf8))
        let photo = try #require(university.photos?.first)
        #expect(photo.displayURL.absoluteString == "https://images.example.org/campus.jpg?token=abc")
    }

    @Test func labelsNativeAndCustomCriteria() {
        let gpa = Criterion(id: "1", name: "GPA", nativeKey: "GPA", dataType: .float)
        let project = Criterion(id: "2", name: "Projet personnel", nativeKey: nil, dataType: .boolean)
        #expect(Labels.criterion(gpa) == "GPA (moyenne sur 4)")
        #expect(Labels.criterion(project) == "Projet personnel")
        #expect(Labels.criterionValue(CriterionValue(id: "a", value: 1, criterion: project)) == "Oui")
        #expect(Labels.criterionValue(CriterionValue(id: "b", value: 3.25, criterion: gpa)) == "3,25")
    }
}
