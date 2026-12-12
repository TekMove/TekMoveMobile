import Foundation
import Observation

protocol SessionService {
    func currentUser() async throws -> SessionUser
    func login(email: String, password: String) async throws -> SessionUser
    func logout() async throws
    func profile() async throws -> StudentProfile
}

private nonisolated struct LoginBody: Encodable, Sendable {
    let email: String
    let password: String
}

extension APIClient: SessionService {
    func currentUser() async throws -> SessionUser {
        try await get("/auth/me")
    }

    func login(email: String, password: String) async throws -> SessionUser {
        try await post("/auth/login", body: LoginBody(email: email, password: password))
    }

    func logout() async throws {
        defer { clearCookies() }
        try await post("/auth/logout")
    }

    func profile() async throws -> StudentProfile {
        try await get("/me/profile")
    }
}

nonisolated enum LoginValidation {
    struct Errors: Equatable, Sendable {
        var email: String?
        var password: String?

        var isEmpty: Bool { email == nil && password == nil }
    }

    static func validate(email: String, password: String) -> Errors {
        var errors = Errors()
        let trimmed = email.trimmingCharacters(in: .whitespaces)
        if trimmed.isEmpty {
            errors.email = "Saisissez votre adresse e-mail, par exemple student1@eccsys.com."
        } else if trimmed.wholeMatch(of: /[^\s@]+@[^\s@]+\.[^\s@]+/) == nil {
            errors.email = "Cette adresse e-mail est incomplète. Format attendu : nom@domaine.com."
        }
        if password.isEmpty {
            errors.password = "Saisissez votre mot de passe."
        }
        return errors
    }

    static func message(for error: APIError) -> String {
        if error.status == 401 {
            return
                "L’adresse e-mail ou le mot de passe est incorrect. Vérifiez les deux champs, en particulier les majuscules du mot de passe."
        }
        return error.userMessage
    }
}

@Observable
final class SessionStore {
    enum State: Equatable {
        case unknown
        case signedOut
        case signedIn(SessionUser)
    }

    private(set) var state: State = .unknown
    private let service: any SessionService

    init(service: any SessionService) {
        self.service = service
    }

    var user: SessionUser? {
        if case .signedIn(let user) = state { return user }
        return nil
    }

    func restore() async {
        do {
            state = .signedIn(try await service.currentUser())
        } catch {
            state = .signedOut
        }
    }

    func login(email: String, password: String) async throws(APIError) {
        do {
            let user = try await service.login(
                email: email.trimmingCharacters(in: .whitespaces),
                password: password
            )
            state = .signedIn(user)
        } catch let error as APIError {
            throw error
        } catch {
            throw .unreachable
        }
    }

    func logout() async {
        try? await service.logout()
        state = .signedOut
    }

    func loadProfile() async throws(APIError) -> StudentProfile {
        do {
            return try await service.profile()
        } catch let error as APIError {
            if error.status == 401 { state = .signedOut }
            throw error
        } catch {
            throw .unreachable
        }
    }
}
