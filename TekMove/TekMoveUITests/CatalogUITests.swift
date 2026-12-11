import XCTest

final class CatalogUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testCatalogExplainsThatTheServerIsUnreachable() {
        let app = UITestLaunch.app()
        app.launch()
        XCTAssertTrue(app.staticTexts["Destinations indisponibles"].waitForExistence(timeout: 20))
        XCTAssertTrue(app.buttons["Réessayer"].exists)
    }

    @MainActor
    func testUnreachableCatalogPassesTheAccessibilityAudit() throws {
        let app = UITestLaunch.app()
        app.launch()
        XCTAssertTrue(app.staticTexts["Destinations indisponibles"].waitForExistence(timeout: 20))
        try auditCurrentScreen(of: app)
    }

    @MainActor
    func testBrowsesTheCatalogAndOpensADestination() throws {
        let app = try UITestLaunch.liveApp()
        app.launch()
        let search = app.textFields["catalog.search"]
        XCTAssertTrue(search.waitForExistence(timeout: 30))
        XCTAssertTrue(app.staticTexts["100 destinations"].exists)
        try auditCurrentScreen(of: app, toleratesUnnamedContrastUnderTabBar: true)

        search.tap()
        search.typeText("tokyo")
        let row = app.buttons.containing(NSPredicate(format: "label CONTAINS 'Tokyo'")).firstMatch
        XCTAssertTrue(row.waitForExistence(timeout: 5))
        row.tap()
        XCTAssertTrue(app.staticTexts["Conditions d’accès, Données fictives"].waitForExistence(timeout: 10))
        try auditCurrentScreen(of: app)
    }

    @MainActor
    func testFiltersNarrowTheCatalog() throws {
        let app = try UITestLaunch.liveApp()
        app.launch()
        XCTAssertTrue(app.staticTexts["100 destinations"].waitForExistence(timeout: 30))
        app.buttons["catalog.filters"].tap()
        app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Continent'")).firstMatch.tap()
        app.buttons["Océanie"].tap()
        try auditCurrentScreen(of: app)
        app.buttons["filters.show"].tap()
        XCTAssertTrue(app.buttons["Filtres (1)"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.staticTexts["100 destinations"].exists)
    }
}
