import Foundation

@testable import TekMove

enum Fixtures {
    static let universityJSON = """
        {
          "id": "3f1c2a3e-1111-4c4d-9e8f-000000000001",
          "name": "Universidade de São Paulo",
          "country": "Brazil",
          "city": "São Paulo",
          "latitude": -23.56,
          "longitude": -46.73,
          "continent": "SOUTH_AMERICA",
          "description": "Grande université publique.",
          "language": "PT",
          "placesAvailable": 8,
          "minGpa": 3.2,
          "requiredEnglishLevelType": "TOEIC",
          "requiredEnglishLevelScore": 785,
          "durationMonths": 5,
          "periodStart": "2027-09-01T00:00:00.000Z",
          "periodEnd": "2028-01-31T00:00:00.000Z",
          "fees": null,
          "costAccommodation": 450,
          "costFood": 300,
          "costTransport": 40,
          "totalMonthlyCost": 790,
          "photos": [
            {
              "id": "3f1c2a3e-2222-4c4d-9e8f-000000000001",
              "universityId": "3f1c2a3e-1111-4c4d-9e8f-000000000001",
              "url": "https://commons.wikimedia.org/wiki/Special:FilePath/USP.jpg",
              "alt": "Bâtiment principal du campus",
              "caption": null,
              "license": "CC BY-SA 4.0",
              "author": "Jane Doe",
              "credit": "https://commons.wikimedia.org/wiki/File:USP.jpg"
            }
          ],
          "modules": [
            {
              "id": "3f1c2a3e-3333-4c4d-9e8f-000000000001",
              "name": "Sistemas distribuídos",
              "code": "MAC0219",
              "description": "Algorithmes et architectures des systèmes répartis.",
              "ECTS": 6,
              "universityId": "3f1c2a3e-1111-4c4d-9e8f-000000000001"
            },
            {
              "id": "3f1c2a3e-3333-4c4d-9e8f-000000000002",
              "name": "Aprendizado de máquina",
              "code": "MAC0460",
              "description": "Bases de l'apprentissage automatique.",
              "ECTS": 5,
              "universityId": "3f1c2a3e-1111-4c4d-9e8f-000000000001"
            }
          ],
          "sources": [
            {
              "fields": ["IDENTITY", "COST_OF_LIVING"],
              "title": "Numbeo",
              "url": "https://www.numbeo.com/cost-of-living/in/Sao-Paulo",
              "accessedAt": "2026-11-05"
            }
          ]
        }
        """

    static func university(
        id: String = UUID().uuidString,
        name: String = "Test University",
        country: String = "France",
        city: String = "Lyon",
        latitude: Double = 0,
        longitude: Double = 0,
        continent: Continent = .europe,
        language: String = "FR",
        englishType: EnglishTest = .ielts,
        englishScore: Double? = 6.5,
        monthlyCost: Double? = 1000
    ) -> University {
        University(
            id: id,
            name: name,
            country: country,
            city: city,
            latitude: latitude,
            longitude: longitude,
            continent: continent,
            description: "Description",
            language: language,
            placesAvailable: 5,
            minGpa: 3,
            requiredEnglishLevelType: englishType,
            requiredEnglishLevelScore: englishScore,
            durationMonths: 5,
            periodStart: Date(timeIntervalSince1970: 0),
            periodEnd: Date(timeIntervalSince1970: 86_400),
            fees: nil,
            costAccommodation: nil,
            costFood: nil,
            costTransport: nil,
            totalMonthlyCost: monthlyCost,
            photos: nil,
            modules: nil,
            sources: nil
        )
    }

    static let myWishesJSON = """
        {
          "locked": false,
          "wishes": [
            {
              "id": "w2",
              "universityId": "u2",
              "rank": 2,
              "createdAt": "2026-11-20T10:00:00.000Z",
              "university": {
                "id": "u2",
                "name": "University of Toronto",
                "city": "Toronto",
                "country": "Canada",
                "continent": "NORTH_AMERICA",
                "minGpa": 3.4,
                "requiredEnglishLevelType": "IELTS",
                "requiredEnglishLevelScore": null
              }
            },
            {
              "id": "w1",
              "universityId": "u1",
              "rank": 1,
              "createdAt": "2026-11-20T10:00:00.000Z",
              "university": {
                "id": "u1",
                "name": "Universidade de São Paulo",
                "city": "São Paulo",
                "country": "Brazil",
                "continent": "SOUTH_AMERICA",
                "minGpa": 3.2,
                "requiredEnglishLevelType": "TOEIC",
                "requiredEnglishLevelScore": 785
              }
            }
          ]
        }
        """

    static func summary(id: String, name: String) -> UniversitySummary {
        UniversitySummary(
            id: id, name: name, city: "Lyon", country: "France", continent: .europe, minGpa: 3,
            requiredEnglishLevelType: .toeic, requiredEnglishLevelScore: 785)
    }

    static func myWishes(ids: [String], shuffled: Bool = false) -> MyWishes {
        let wishes = ids.enumerated().map { offset, id in
            Wish(
                id: "w-\(id)", universityId: id, rank: offset + 1, university: summary(id: id, name: "Université \(id)")
            )
        }
        return MyWishes(locked: false, wishes: shuffled ? wishes.reversed() : wishes)
    }

    static let student = SessionUser(id: "u1", email: "student1@eccsys.com", name: "Student 1", role: .student)

    static func temporaryDirectory() -> URL {
        FileManager.default.temporaryDirectory.appending(path: "TekMoveTests-\(UUID().uuidString)")
    }
}
