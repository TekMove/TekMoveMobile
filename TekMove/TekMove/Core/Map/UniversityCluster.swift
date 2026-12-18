import MapKit

nonisolated struct UniversityCluster: Identifiable, Equatable, Sendable {
    let anchor: University
    private(set) var universities: [University]

    var id: String { anchor.id }
    var isSingle: Bool { universities.count == 1 }

    var label: String {
        isSingle
            ? "\(anchor.name), \(anchor.locationLabel)"
            : "Groupe de \(universities.count) universités, autour de \(anchor.locationLabel)"
    }

    static func group(_ universities: [University], within radius: Double) -> [UniversityCluster] {
        var clusters: [UniversityCluster] = []
        for university in universities {
            let point = university.mapPoint
            let nearest = clusters.indices
                .map { (index: $0, distance: clusters[$0].anchor.mapPoint.planarDistance(to: point)) }
                .min { $0.distance < $1.distance }
            if let nearest, nearest.distance < radius {
                clusters[nearest.index].universities.append(university)
            } else {
                clusters.append(UniversityCluster(anchor: university, universities: [university]))
            }
        }
        return clusters
    }
}

nonisolated enum MapFraming {
    static let world = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 30, longitude: 10),
        span: MKCoordinateSpan(latitudeDelta: 110, longitudeDelta: 130)
    )

    static func rect(around universities: [University]) -> MKMapRect? {
        guard let first = universities.first else { return nil }
        let bounds = universities.reduce(MKMapRect(origin: first.mapPoint, size: MKMapSize())) {
            $0.union(MKMapRect(origin: $1.mapPoint, size: MKMapSize()))
        }
        let minimumMeters = universities.count == 1 ? 300_000.0 : 2_000.0
        let minimum = minimumMeters * MKMapPointsPerMeterAtLatitude(first.latitude)
        let width = max(bounds.width * 1.5, minimum)
        let height = max(bounds.height * 1.5, minimum)
        return MKMapRect(x: bounds.midX - width / 2, y: bounds.midY - height / 2, width: width, height: height)
    }
}

nonisolated extension University {
    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }

    var mapPoint: MKMapPoint { MKMapPoint(coordinate) }
}

nonisolated extension MKMapPoint {
    func planarDistance(to other: MKMapPoint) -> Double {
        hypot(x - other.x, y - other.y)
    }
}
