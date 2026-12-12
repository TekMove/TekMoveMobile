import SwiftUI

struct LoginView: View {
    private enum Field: Hashable {
        case email
        case password
    }

    @Environment(SessionStore.self) private var session
    @State private var email = ""
    @State private var password = ""
    @State private var errors = LoginValidation.Errors()
    @State private var formError: String?
    @State private var isSubmitting = false
    @FocusState private var focus: Field?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Logo()
                    .frame(maxWidth: 240)
                FictiveNotice()
                Text("Connexion")
                    .font(AppFont.title)
                    .foregroundStyle(Palette.navy)
                    .accessibilityAddTraits(.isHeader)
                Text(
                    "Connectez-vous pour consulter votre dossier. Vos identifiants sont les mêmes que sur le site web."
                )
                .font(AppFont.body)
                .foregroundStyle(Palette.textSecondary)

                if let formError {
                    FormErrorBox(message: formError)
                }

                FormField(label: "Adresse e-mail", hint: "Exemple : student1@eccsys.com", error: errors.email) {
                    TextField("", text: $email)
                        .textContentType(.username)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .submitLabel(.next)
                        .focused($focus, equals: .email)
                        .onSubmit { focus = .password }
                        .accessibilityIdentifier("login.email")
                }

                FormField(label: "Mot de passe", error: errors.password) {
                    SecureField("", text: $password)
                        .textContentType(.password)
                        .submitLabel(.go)
                        .focused($focus, equals: .password)
                        .onSubmit { Task { await submit() } }
                        .accessibilityIdentifier("login.password")
                }

                Button {
                    Task { await submit() }
                } label: {
                    if isSubmitting {
                        ProgressView()
                            .tint(Palette.onNavy)
                            .accessibilityLabel("Connexion en cours")
                    } else {
                        Text("Se connecter")
                    }
                }
                .buttonStyle(.primary)
                .disabled(isSubmitting)
                .accessibilityIdentifier("login.submit")
            }
            .padding(16)
        }
        .scrollDismissesKeyboard(.interactively)
    }

    private func submit() async {
        formError = nil
        errors = LoginValidation.validate(email: email, password: password)
        guard errors.isEmpty else {
            focus = errors.email != nil ? .email : .password
            let count = [errors.email, errors.password].compactMap { $0 }.count
            AccessibilityNotification.Announcement(
                count == 1 ? "Un champ est à corriger." : "\(count) champs sont à corriger."
            ).post()
            return
        }
        isSubmitting = true
        defer { isSubmitting = false }
        do {
            try await session.login(email: email, password: password)
            password = ""
        } catch {
            let message = LoginValidation.message(for: error)
            formError = message
            AccessibilityNotification.Announcement("La connexion n’a pas abouti. \(message)").post()
        }
    }
}

private struct FormErrorBox: View {
    let message: String

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            Image(systemName: "exclamationmark.circle.fill")
                .foregroundStyle(Palette.error)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 4) {
                Text("La connexion n’a pas abouti :")
                    .font(AppFont.headline)
                Text(message)
                    .font(AppFont.body)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .foregroundStyle(Palette.text)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Palette.background, in: RoundedRectangle(cornerRadius: 10))
        .overlay(RoundedRectangle(cornerRadius: 10).strokeBorder(Palette.error, lineWidth: 2))
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("login.formError")
    }
}

private struct FormField<Input: View>: View {
    let label: String
    var hint: String?
    let error: String?
    @ViewBuilder let input: Input

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .font(AppFont.headline)
                .foregroundStyle(Palette.text)
                .accessibilityHidden(true)
            if let hint {
                Text(hint)
                    .font(AppFont.subheadline)
                    .foregroundStyle(Palette.textSecondary)
                    .accessibilityHidden(true)
            }
            input
                .font(AppFont.body)
                .foregroundStyle(Palette.text)
                .padding(.horizontal, 12)
                .padding(.vertical, 12)
                .frame(minHeight: 48)
                .background(Palette.background, in: RoundedRectangle(cornerRadius: 8))
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .strokeBorder(
                            error == nil ? Palette.borderControl : Palette.error, lineWidth: error == nil ? 1 : 2)
                )
                .accessibilityLabel(label)
                .accessibilityHint([error.map { "Erreur : \($0)" }, hint].compactMap { $0 }.joined(separator: ". "))
            if let error {
                Label {
                    Text(error)
                        .font(AppFont.subheadline)
                        .fixedSize(horizontal: false, vertical: true)
                } icon: {
                    Image(systemName: "exclamationmark.circle")
                        .accessibilityHidden(true)
                }
                .foregroundStyle(Palette.error)
            }
        }
    }
}
