import MapKit
import SwiftUI

struct DestinationsMap: View {
    let universities: [University]
    let showsEverything: Bool
    @Binding var selection: University?
    let onOpen: (University) -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var position = MapCameraPosition.region(MapFraming.world)
    @State private var camera: MapCamera?
    @State private var visibleRect: MKMapRect?
    @State private var width: CGFloat = 0
    @AccessibilityFocusState private var isCardFocused: Bool

    private static let clusterSpacing = 48.0

    var body: some View {
        VStack(spacing: 0) {
            map
                .frame(minHeight: dynamicTypeSize.isAccessibilitySize ? 440 : 160)
            if let selection {
                card(for: selection)
            }
        }
    }

    private var map: some View {
        Map(position: $position, interactionModes: [.pan, .zoom]) {
            ForEach(clusters) { cluster in
                Annotation(cluster.label, coordinate: cluster.anchor.coordinate) {
                    ClusterMarker(cluster: cluster, isSelected: isSelected(cluster)) { activate(cluster) }
                }
                .annotationTitles(.hidden)
            }
        }
        .mapStyle(.standard(elevation: .flat, pointsOfInterest: .excludingAll))
        .onMapCameraChange(frequency: .onEnd) { context in
            camera = context.camera
            visibleRect = context.rect
        }
        .onGeometryChange(for: CGFloat.self) {
            $0.size.width
        } action: {
            width = $0
        }
        .overlay(alignment: .topTrailing) { zoomControls }
        .onAppear {
            if let selection, let rect = MapFraming.rect(around: [selection]) {
                position = .rect(rect)
            } else {
                frame()
            }
        }
        .onChange(of: universities) {
            if let selection, !universities.contains(selection) { self.selection = nil }
            frame()
        }
    }

    private var clusters: [UniversityCluster] {
        guard let visibleRect, width > 0 else { return [] }
        let pointsPerPixel = visibleRect.width / width
        let steppedScale = exp2((log2(pointsPerPixel) * 4).rounded(.up) / 4)
        return UniversityCluster.group(universities, within: Self.clusterSpacing * steppedScale)
    }

    private var zoomControls: some View {
        VStack(spacing: 8) {
            MapControlButton(title: "Zoom avant", systemImage: "plus") { zoom(by: 0.4) }
            MapControlButton(title: "Zoom arrière", systemImage: "minus") { zoom(by: 2.5) }
            MapControlButton(title: "Recadrer la carte", systemImage: "arrow.up.left.and.arrow.down.right") { frame() }
        }
        .padding(12)
    }

    private func card(for university: University) -> some View {
        HStack(alignment: .top, spacing: 4) {
            Button {
                onOpen(university)
            } label: {
                DestinationRow(university: university)
            }
            .buttonStyle(.plain)
            .accessibilityFocused($isCardFocused)
            .accessibilityIdentifier("map.card")
            Button {
                selection = nil
            } label: {
                Image(systemName: "xmark")
                    .font(.body.weight(.semibold))
                    .foregroundStyle(Palette.navy)
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
            }
            .accessibilityLabel("Fermer l’aperçu")
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.leading, 16)
        .padding(.vertical, 6)
        .background(Palette.background)
        .overlay(alignment: .top) { Divider() }
    }

    private func isSelected(_ cluster: UniversityCluster) -> Bool {
        selection.map(cluster.universities.contains) ?? false
    }

    private func activate(_ cluster: UniversityCluster) {
        if cluster.isSingle {
            selection = cluster.anchor
            if let camera {
                move(to: .camera(MapCamera(centerCoordinate: cluster.anchor.coordinate, distance: camera.distance)))
            }
            isCardFocused = true
        } else if let rect = MapFraming.rect(around: cluster.universities) {
            move(to: .rect(rect))
        }
    }

    private func zoom(by factor: Double) {
        guard let camera else { return }
        move(to: .camera(MapCamera(centerCoordinate: camera.centerCoordinate, distance: camera.distance * factor)))
    }

    private func frame() {
        if !showsEverything, let rect = MapFraming.rect(around: universities) {
            move(to: .rect(rect))
        } else {
            move(to: .region(MapFraming.world))
        }
    }

    private func move(to target: MapCameraPosition) {
        withAnimation(reduceMotion ? nil : .easeInOut) { position = target }
    }
}

private struct ClusterMarker: View {
    let cluster: UniversityCluster
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Group {
                if cluster.isSingle {
                    Image(systemName: "graduationcap.fill")
                        .font(.system(size: isSelected ? 17 : 13))
                        .frame(width: isSelected ? 40 : 30, height: isSelected ? 40 : 30)
                } else {
                    Text("\(cluster.universities.count)")
                        .font(.custom(FontName.semiBold, fixedSize: 16))
                        .frame(width: 38, height: 38)
                }
            }
            .foregroundStyle(Palette.onNavy)
            .background(isSelected ? Palette.primary : Palette.navy, in: Circle())
            .overlay(Circle().strokeBorder(Palette.onNavy, lineWidth: 2))
            .frame(width: 44, height: 44)
            .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(cluster.label)
        .accessibilityHint(cluster.isSingle ? "Affiche l’aperçu de l’université." : "Zoome pour séparer le groupe.")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

private struct MapControlButton: View {
    let title: String
    let systemImage: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(Palette.navy)
                .frame(width: 44, height: 44)
                .background(Palette.background, in: RoundedRectangle(cornerRadius: 8))
                .overlay(RoundedRectangle(cornerRadius: 8).strokeBorder(Palette.borderControl))
                .contentShape(RoundedRectangle(cornerRadius: 8))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title)
    }
}
