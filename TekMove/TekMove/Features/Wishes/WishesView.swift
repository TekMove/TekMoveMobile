import SwiftUI

struct WishesView: View {
    @Environment(WishesStore.self) private var wishes
    @Environment(SessionStore.self) private var session
    @State private var pickingIndex: Int?
    @AccessibilityFocusState private var focusedFeedback: Bool

    var body: some View {
        Group {
            switch wishes.phase {
            case .idle, .loading:
                LoadingStateView(label: "Chargement de vos vœux…")
            case .failed(let error):
                ErrorStateView(title: "Vœux indisponibles", message: error.userMessage) {
                    Task { await wishes.load() }
                }
            case .loaded:
                form
            }
        }
        .background(Palette.background)
        .navigationTitle("Mes vœux")
        .navigationBarTitleDisplayMode(.inline)
        .task { await wishes.load() }
        .onChange(of: wishes.phase) { _, phase in
            if case .failed(let error) = phase, error.status == 401 {
                Task { await session.logout() }
            }
        }
        .sheet(item: Binding(get: { pickingIndex.map(PickedSlot.init) }, set: { pickingIndex = $0?.index })) {
            slot in
            UniversityPicker(rank: slot.index + 1, excluded: excludedIds(for: slot.index)) { choice in
                wishes.choose(choice, at: slot.index)
            }
        }
    }

    private var form: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                intro
                ForEach(0..<WishesStore.wishCount, id: \.self) { index in
                    WishSlot(
                        index: index,
                        choice: wishes.choices[index],
                        error: wishes.errors[index],
                        locked: wishes.locked,
                        onPick: { pickingIndex = index },
                        onRemove: { wishes.remove(at: index) },
                        onMove: { offset in wishes.move(from: index, by: offset) }
                    )
                }
                if !wishes.locked {
                    footer
                }
            }
            .padding(16)
        }
        .refreshable { await wishes.load() }
    }

    private var intro: some View {
        VStack(alignment: .leading, spacing: 12) {
            if wishes.locked {
                Text(
                    "Les résultats sont publiés : vos vœux ne peuvent plus être modifiés. Consultez votre résultat dans Mon espace."
                )
                .font(AppFont.body)
                .foregroundStyle(Palette.text)
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Palette.surface, in: RoundedRectangle(cornerRadius: 12))
                .accessibilityIdentifier("wishes.locked")
            } else {
                Text(
                    "Classez \(WishesStore.wishCount) universités par ordre de préférence. Le vœu 1 est celui que vous souhaitez le plus. Les \(WishesStore.wishCount) vœux sont obligatoires."
                )
                .font(AppFont.body)
                .foregroundStyle(Palette.text)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private var footer: some View {
        VStack(alignment: .leading, spacing: 12) {
            if let message = wishes.saveError {
                Text(message)
                    .font(AppFont.body)
                    .foregroundStyle(Palette.error)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("wishes.saveError")
                    .accessibilityFocused($focusedFeedback)
            } else if wishes.savedAt != nil {
                Label("Vos vœux sont enregistrés.", systemImage: "checkmark.circle.fill")
                    .font(AppFont.bodyMedium)
                    .foregroundStyle(Palette.success)
                    .accessibilityIdentifier("wishes.saved")
                    .accessibilityFocused($focusedFeedback)
            }
            Button(wishes.isSaving ? "Enregistrement…" : "Enregistrer mes vœux") {
                Task {
                    await wishes.save()
                    focusedFeedback = true
                }
            }
            .buttonStyle(.primary)
            .disabled(wishes.isSaving || !wishes.hasChanges)
            .accessibilityIdentifier("wishes.save")
        }
    }

    private func excludedIds(for index: Int) -> Set<String> {
        var ids = wishes.chosenIds
        if let current = wishes.choices[index]?.id { ids.remove(current) }
        return ids
    }
}

private struct PickedSlot: Identifiable {
    let index: Int
    var id: Int { index }
}

private struct WishSlot: View {
    let index: Int
    let choice: WishChoice?
    let error: String?
    let locked: Bool
    let onPick: () -> Void
    let onRemove: () -> Void
    let onMove: (Int) -> Void
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        Card {
            Text("Vœu \(index + 1)")
                .font(AppFont.title3)
                .foregroundStyle(Palette.navy)
                .accessibilityAddTraits(.isHeader)
            if let choice {
                Text(choice.name)
                    .font(AppFont.headline)
                    .foregroundStyle(Palette.text)
                    .fixedSize(horizontal: false, vertical: true)
                Text(choice.locationLabel)
                    .font(AppFont.subheadline)
                    .foregroundStyle(Palette.textSecondary)
            } else {
                Text("Aucune université choisie")
                    .font(AppFont.body)
                    .foregroundStyle(Palette.textSecondary)
            }
            if let error {
                Label(error, systemImage: "exclamationmark.circle.fill")
                    .font(AppFont.subheadline)
                    .foregroundStyle(Palette.error)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("wishes.error.\(index + 1)")
            }
            if !locked {
                actions
            }
        }
        .accessibilityIdentifier("wishes.slot.\(index + 1)")
    }

    private var actions: some View {
        let layout =
            dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(spacing: 8)) : AnyLayout(HStackLayout(spacing: 8))
        return VStack(spacing: 8) {
            layout {
                Button(choice == nil ? "Choisir" : "Changer", action: onPick)
                    .accessibilityLabel(choice == nil ? "Choisir le vœu \(index + 1)" : "Changer le vœu \(index + 1)")
                    .accessibilityIdentifier("wishes.pick.\(index + 1)")
                if choice != nil {
                    Button("Retirer", action: onRemove)
                        .accessibilityLabel("Retirer le vœu \(index + 1)")
                }
            }
            layout {
                if index > 0 {
                    Button("Monter") { onMove(-1) }
                        .accessibilityLabel("Monter le vœu \(index + 1) au rang \(index)")
                }
                if index < WishesStore.wishCount - 1 {
                    Button("Descendre") { onMove(1) }
                        .accessibilityLabel("Descendre le vœu \(index + 1) au rang \(index + 2)")
                }
            }
        }
        .buttonStyle(.secondary)
        .padding(.top, 4)
    }
}
