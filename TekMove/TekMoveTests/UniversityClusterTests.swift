import MapKit
import Testing

@testable import TekMove

struct UniversityClusterTests {
    private let harvard = Fixtures.university(id: "harvard", latitude: 42.3770, longitude: -71.1167)
    private let mit = Fixtures.university(id: "mit", latitude: 42.3601, longitude: -71.0942)
    private let tokyo = Fixtures.university(id: "tokyo", latitude: 35.7134, longitude: 139.7623)

    @Test func groupsOnlyCloseUniversities() {
        let radius = 10_000 * MKMapPointsPerMeterAtLatitude(42)
        let clusters = UniversityCluster.group([harvard, mit, tokyo], within: radius)
        #expect(clusters.map { $0.universities.map(\.id) } == [["harvard", "mit"], ["tokyo"]])
    }

    @Test func separatesTheGroupWhenZoomingIn() {
        let radius = 1_000 * MKMapPointsPerMeterAtLatitude(42)
        let clusters = UniversityCluster.group([harvard, mit, tokyo], within: radius)
        #expect(clusters.count == 3)
        #expect(clusters.map(\.universities.count) == [1, 1, 1])
    }

    @Test func keepsEveryUniversityAndNeverOverlapsMarkers() {
        let universities = (0..<100).map {
            Fixtures.university(id: "u\($0)", latitude: Double($0 % 10) * 3, longitude: Double($0 / 10) * 3)
        }
        let radius = 2_000_000.0
        let clusters = UniversityCluster.group(universities, within: radius)
        #expect(Set(clusters.flatMap(\.universities)) == Set(universities))
        for (index, cluster) in clusters.enumerated() {
            for other in clusters[(index + 1)...] {
                #expect(cluster.anchor.mapPoint.planarDistance(to: other.anchor.mapPoint) >= radius)
            }
        }
    }

    @Test func describesMarkers() {
        let clusters = UniversityCluster.group([harvard, mit], within: .infinity)
        #expect(clusters.first?.label == "Groupe de 2 universités, autour de Lyon, France")
        #expect(UniversityCluster.group([harvard], within: 1).first?.label == "Test University, Lyon, France")
    }

    @Test func framesAllUniversities() throws {
        let rect = try #require(MapFraming.rect(around: [harvard, mit, tokyo]))
        #expect([harvard, mit, tokyo].allSatisfy { rect.contains($0.mapPoint) })
        #expect(MapFraming.rect(around: []) == nil)
    }

    @Test func keepsAMinimumSizeAroundASingleUniversity() throws {
        let rect = try #require(MapFraming.rect(around: [tokyo]))
        let meters = rect.width / MKMapPointsPerMeterAtLatitude(tokyo.latitude)
        #expect(abs(meters - 300_000) < 1)
        #expect(rect.contains(tokyo.mapPoint))
    }
}
