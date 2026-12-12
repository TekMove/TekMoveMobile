import Foundation
import Testing
import UIKit

@testable import TekMove

final class FakeSession: SessionService {
    var current: Result<SessionUser, APIError> = .failure(.http(status: 401, detail: "Unauthorized"))
    var loginResult: Result<SessionUser, APIError> = .success(Fixtures.student)
    var profileResult: Result<StudentProfile, APIError> = .failure(.http(status: 401, detail: "Unauthorized"))
    private(set) var loggedOut = false
    private(set) var lastEmail: String?

    func currentUser() async throws -> SessionUser { try current.get() }

    func login(email: String, password: String) async throws -> SessionUser {
        lastEmail = email
        return try loginResult.get()
    }

    func logout() async throws { loggedOut = true }

    func profile() async throws -> StudentProfile { try profileResult.get() }
}

@MainActor
struct SessionStoreTests {
    @Test func restoresAnExistingSession() async {
        let service = FakeSession()
        service.current = .success(Fixtures.student)
        let store = SessionStore(service: service)
        await store.restore()
        #expect(store.user == Fixtures.student)
    }

    @Test func isSignedOutWithoutAValidCookie() async {
        let store = SessionStore(service: FakeSession())
        #expect(store.state == .unknown)
        await store.restore()
        #expect(store.state == .signedOut)
    }

    @Test func signsInWithATrimmedEmail() async throws {
        let service = FakeSession()
        let store = SessionStore(service: service)
        try await store.login(email: "  student1@eccsys.com ", password: "secret")
        #expect(service.lastEmail == "student1@eccsys.com")
        #expect(store.user == Fixtures.student)
    }

    @Test func keepsTheUserSignedOutWhenCredentialsAreWrong() async {
        let service = FakeSession()
        service.loginResult = .failure(.http(status: 401, detail: "Invalid credentials"))
        let store = SessionStore(service: service)
        await store.restore()
        await #expect(throws: APIError.http(status: 401, detail: "Invalid credentials")) {
            try await store.login(email: "student1@eccsys.com", password: "wrong")
        }
        #expect(store.state == .signedOut)
    }

    @Test func signsOutLocallyEvenIfTheServerCannotBeReached() async {
        let service = FakeSession()
        service.current = .success(Fixtures.student)
        let store = SessionStore(service: service)
        await store.restore()
        await store.logout()
        #expect(service.loggedOut)
        #expect(store.state == .signedOut)
    }

    @Test func signsOutWhenTheSessionExpiredWhileLoadingTheProfile() async {
        let service = FakeSession()
        service.current = .success(Fixtures.student)
        let store = SessionStore(service: service)
        await store.restore()
        await #expect(throws: APIError.self) { _ = try await store.loadProfile() }
        #expect(store.state == .signedOut)
    }
}

@MainActor
struct LoginValidationTests {
    @Test func asksForBothFields() {
        let errors = LoginValidation.validate(email: " ", password: "")
        #expect(errors.email == "Saisissez votre adresse e-mail, par exemple student1@eccsys.com.")
        #expect(errors.password == "Saisissez votre mot de passe.")
    }

    @Test func explainsAnIncompleteEmail() {
        let errors = LoginValidation.validate(email: "student1@eccsys", password: "x")
        #expect(errors.email == "Cette adresse e-mail est incomplète. Format attendu : nom@domaine.com.")
        #expect(errors.password == nil)
    }

    @Test func acceptsAValidForm() {
        #expect(LoginValidation.validate(email: "student1@eccsys.com", password: "x").isEmpty)
    }

    @Test func explainsWrongCredentialsAndOtherErrors() {
        #expect(
            LoginValidation.message(for: .http(status: 401, detail: "")).hasPrefix(
                "L’adresse e-mail ou le mot de passe est incorrect."))
        #expect(LoginValidation.message(for: .unreachable) == APIError.unreachable.userMessage)
    }
}

@MainActor
struct FontTests {
    @Test func registersEveryBundledFont() {
        FontRegistrar.registerBundledFonts()
        for name in FontName.all {
            #expect(UIFont(name: name, size: 17) != nil, "Police manquante : \(name)")
        }
    }
}
