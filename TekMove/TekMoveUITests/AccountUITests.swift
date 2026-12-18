import XCTest

final class AccountUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testLoginFormExplainsEachMissingField() {
        let app = UITestLaunch.app()
        app.launch()
        app.openTab("Mon espace")
        let submit = app.buttons["login.submit"]
        XCTAssertTrue(submit.waitForExistence(timeout: 20))
        submit.tap()
        let emailError = app.staticTexts["Saisissez votre adresse e-mail, par exemple student1@eccsys.com."]
        XCTAssertTrue(emailError.waitForExistence(timeout: 20))
        XCTAssertTrue(app.staticTexts["Saisissez votre mot de passe."].waitForExistence(timeout: 20))
    }

    @MainActor
    func testLoginReportsAnUnreachableServer() {
        let app = UITestLaunch.app()
        app.launch()
        app.openTab("Mon espace")
        let email = app.textFields["login.email"]
        XCTAssertTrue(email.waitForExistence(timeout: 20))
        email.tap()
        email.typeText("student1@eccsys.com")
        let password = app.secureTextFields["login.password"]
        password.tap()
        password.typeText("motdepasse")
        app.buttons["login.submit"].tap()
        XCTAssertTrue(app.descendants(matching: .any)["login.formError"].waitForExistence(timeout: 20))
    }

    @MainActor
    func testLoginScreenPassesTheAccessibilityAudit() throws {
        let app = UITestLaunch.app()
        app.launch()
        app.openTab("Mon espace")
        XCTAssertTrue(app.buttons["login.submit"].waitForExistence(timeout: 20))
        try auditCurrentScreen(of: app)
    }

    @MainActor
    func testSignsInAndShowsTheStudentRecord() throws {
        let app = try UITestLaunch.liveApp()
        let password = UITestLaunch.livePassword
        try XCTSkipIf(password.isEmpty, "Définissez TEKMOVE_UITEST_PASSWORD (mot de passe de student1).")
        app.launch()
        app.openTab("Mon espace")
        let email = app.textFields["login.email"]
        XCTAssertTrue(email.waitForExistence(timeout: 30))
        email.tap()
        email.typeText("student1@eccsys.com")
        let field = app.secureTextFields["login.password"]
        field.tap()
        field.typeText(password)
        app.buttons["login.submit"].tap()
        XCTAssertTrue(app.staticTexts["Mon dossier de candidature"].waitForExistence(timeout: 20))
        XCTAssertTrue(
            app.staticTexts.containing(NSPredicate(format: "label BEGINSWITH 'GPA'")).firstMatch.waitForExistence(
                timeout: 20))
        try auditCurrentScreen(of: app)
        app.buttons["profile.logout"].tap()
        XCTAssertTrue(app.buttons["login.submit"].waitForExistence(timeout: 20))
    }

    @MainActor
    func testOpensTheWishesAndPassesTheAccessibilityAudit() throws {
        let app = try UITestLaunch.liveApp()
        let password = UITestLaunch.livePassword
        try XCTSkipIf(password.isEmpty, "Définissez TEKMOVE_UITEST_PASSWORD (mot de passe de student1).")
        app.launch()
        app.openTab("Mon espace")
        let email = app.textFields["login.email"]
        XCTAssertTrue(email.waitForExistence(timeout: 30))
        email.tap()
        email.typeText("student1@eccsys.com")
        let field = app.secureTextFields["login.password"]
        field.tap()
        field.typeText(password)
        app.buttons["login.submit"].tap()
        let link = app.buttons["profile.wishes"]
        XCTAssertTrue(link.waitForExistence(timeout: 20))
        link.tap()
        XCTAssertTrue(app.staticTexts["Vœu 1"].waitForExistence(timeout: 20))
        XCTAssertTrue(app.staticTexts["Vœu 5"].exists)
        try auditCurrentScreen(of: app)
        if app.buttons["wishes.pick.1"].exists {
            app.buttons["wishes.pick.1"].tap()
            XCTAssertTrue(app.navigationBars["Vœu 1"].waitForExistence(timeout: 10))
            try auditCurrentScreen(of: app)
            app.buttons["Annuler"].tap()
        }
    }

    @MainActor
    func testOpensTheResultAndPassesTheAccessibilityAudit() throws {
        let app = try UITestLaunch.liveApp()
        let password = UITestLaunch.livePassword
        try XCTSkipIf(password.isEmpty, "Définissez TEKMOVE_UITEST_PASSWORD (mot de passe de student1).")
        app.launch()
        app.openTab("Mon espace")
        let email = app.textFields["login.email"]
        XCTAssertTrue(email.waitForExistence(timeout: 30))
        email.tap()
        email.typeText("student1@eccsys.com")
        let field = app.secureTextFields["login.password"]
        field.tap()
        field.typeText(password)
        app.buttons["login.submit"].tap()
        let link = app.buttons["profile.assignment"]
        XCTAssertTrue(link.waitForExistence(timeout: 20))
        link.tap()
        let titles = ["Votre affectation", "Aucune affectation", "Les résultats ne sont pas encore publiés"]
        let heading = app.staticTexts.matching(NSPredicate(format: "label IN %@", titles)).firstMatch
        XCTAssertTrue(heading.waitForExistence(timeout: 20))
        try auditCurrentScreen(of: app)
    }
}
