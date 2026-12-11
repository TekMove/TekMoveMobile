import SwiftUI

struct FictionBadge: View {
    var body: some View {
        Text("Fictif")
            .font(AppFont.badge)
            .foregroundStyle(Palette.fictionText)
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .background(Palette.fictionBackground, in: RoundedRectangle(cornerRadius: 4))
            .accessibilityLabel("Données fictives")
    }
}

struct FictiveNotice: View {
    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            Image(systemName: "info.circle")
                .foregroundStyle(Palette.accentOnNavy)
                .accessibilityHidden(true)
            Text(message)
                .foregroundStyle(Palette.onNavy)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Palette.navy, in: RoundedRectangle(cornerRadius: 10))
        .accessibilityElement(children: .combine)
    }

    private var message: AttributedString {
        var notice = AttributedString("\(Labels.fictiveNotice). ")
        notice.font = AppFont.subheadlineSemiBold
        var detail = AttributedString(
            "ECCSYS est une école fictive : les universités sont réelles, les accords d’échange ne le sont pas.")
        detail.font = AppFont.subheadline
        return notice + detail
    }
}

struct SectionHeading: View {
    let title: String
    var showsFictionBadge = false

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text(title)
                .font(AppFont.title3)
                .foregroundStyle(Palette.navy)
            if showsFictionBadge {
                FictionBadge()
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }
}

struct InfoRow: View {
    let label: String
    let value: String
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        Group {
            if dynamicTypeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: 2) {
                    Text(label).font(AppFont.subheadline).foregroundStyle(Palette.textSecondary)
                    Text(value).font(AppFont.headline).foregroundStyle(Palette.text)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            } else {
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    Text(label)
                        .font(AppFont.body)
                        .foregroundStyle(Palette.text)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Text(value)
                        .font(AppFont.headline)
                        .foregroundStyle(Palette.text)
                        .multilineTextAlignment(.trailing)
                }
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.vertical, 6)
        .accessibilityElement(children: .combine)
    }
}

struct Card<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            content
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Palette.background, in: RoundedRectangle(cornerRadius: 12))
        .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(Palette.borderDecorative, lineWidth: 1))
    }
}

struct LoadingStateView: View {
    let label: String

    var body: some View {
        VStack(spacing: 12) {
            ProgressView()
                .controlSize(.large)
                .tint(Palette.navy)
            Text(label)
                .font(AppFont.body)
                .foregroundStyle(Palette.textSecondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding()
        .accessibilityElement(children: .combine)
    }
}

struct ErrorStateView: View {
    let title: String
    let message: String
    var retry: (() -> Void)?

    var body: some View {
        ScrollView {
            content
        }
        .defaultScrollAnchor(.center)
    }

    private var content: some View {
        VStack(spacing: 16) {
            Image(systemName: "exclamationmark.triangle")
                .font(.largeTitle)
                .foregroundStyle(Palette.error)
                .accessibilityHidden(true)
            Text(title)
                .font(AppFont.title3)
                .foregroundStyle(Palette.navy)
                .multilineTextAlignment(.center)
                .accessibilityAddTraits(.isHeader)
            Text(message)
                .font(AppFont.body)
                .foregroundStyle(Palette.text)
                .multilineTextAlignment(.center)
            if let retry {
                Button("Réessayer", action: retry)
                    .buttonStyle(.primary)
                    .frame(maxWidth: 320)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(24)
        .frame(maxWidth: .infinity)
    }
}

struct Logo: View {
    enum Variant {
        case full
        case compact
    }

    var variant = Variant.full
    var onNavy = false

    var body: some View {
        Image(imageName)
            .resizable()
            .scaledToFit()
            .accessibilityLabel("ECCSYS, École Continentale du Code et des Systèmes")
    }

    private var imageName: String {
        switch (variant, onNavy) {
        case (.full, false): "LogoFull"
        case (.full, true): "LogoFullMarine"
        case (.compact, false): "LogoCompact"
        case (.compact, true): "LogoCompactMarine"
        }
    }
}
