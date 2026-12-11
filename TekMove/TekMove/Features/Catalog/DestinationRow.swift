import SwiftUI

struct DestinationRow: View {
    let university: University
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            if !dynamicTypeSize.isAccessibilitySize {
                PhotoThumbnail(photo: university.photos?.first)
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(university.name)
                    .font(AppFont.headline)
                    .foregroundStyle(Palette.navy)
                Text("\(university.locationLabel) · \(university.continent.label)")
                    .font(AppFont.subheadline)
                    .foregroundStyle(Palette.textSecondary)
                Text("Cours en \(university.languageLabel.lowercased()) · Anglais : \(university.englishLevelLabel)")
                    .font(AppFont.subheadline)
                    .foregroundStyle(Palette.text)
                Text("Coût de la vie : \(university.monthlyCostLabel)")
                    .font(AppFont.subheadline)
                    .foregroundStyle(Palette.text)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Image(systemName: "chevron.right")
                .font(.body.weight(.semibold))
                .foregroundStyle(Palette.textSecondary)
                .frame(maxHeight: .infinity)
                .accessibilityHidden(true)
        }
        .padding(.vertical, 6)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityHint("Ouvre la fiche de la destination.")
    }
}

private struct PhotoThumbnail: View {
    let photo: UniversityPhoto?

    var body: some View {
        RoundedRectangle(cornerRadius: 8)
            .fill(Palette.surface)
            .frame(width: 64, height: 64)
            .overlay {
                if let photo {
                    AsyncImage(url: photo.displayURL) { image in
                        image.resizable().scaledToFill()
                    } placeholder: {
                        Image(systemName: "building.columns")
                            .foregroundStyle(Palette.textSubtle)
                    }
                } else {
                    Image(systemName: "building.columns")
                        .foregroundStyle(Palette.textSubtle)
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 8))
            .accessibilityHidden(true)
    }
}
