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
        XCTAssertTrue(resultCount(in: app).waitForExistence(timeout: 10))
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
        let count = resultCount(in: app)
        XCTAssertTrue(count.waitForExistence(timeout: 30))
        let unfiltered = count.label
        app.buttons["catalog.filters"].tap()
        app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Continent'")).firstMatch.tap()
        app.buttons["Océanie"].tap()
        try auditCurrentScreen(of: app)
        app.buttons["filters.show"].tap()
        XCTAssertTrue(app.buttons["Filtres (1)"].waitForExistence(timeout: 5))
        XCTAssertNotEqual(resultCount(in: app).label, unfiltered)
    }

    @MainActor
    func testOpensADestinationFromTheMap() throws {
        let app = try UITestLaunch.liveApp()
        app.launch()
        let mapMode = app.buttons["catalog.mode.map"]
        XCTAssertTrue(mapMode.waitForExistence(timeout: 30))
        mapMode.tap()
        let cluster = app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Groupe de'")).firstMatch
        XCTAssertTrue(cluster.waitForExistence(timeout: 20))
        try auditCurrentScreen(of: app, showsMap: true)

        let search = app.textFields["catalog.search"]
        search.tap()
        search.typeText("dakar\n")
        let pin = app.buttons.matching(NSPredicate(format: "label CONTAINS 'Dakar, Sénégal'")).firstMatch
        XCTAssertTrue(pin.waitForExistence(timeout: 10))
        waitUntilStill(pin)
        pin.tap()
        let card = app.buttons["map.card"]
        XCTAssertTrue(card.waitForExistence(timeout: 5))
        try auditCurrentScreen(of: app, showsMap: true)
        card.tap()
        XCTAssertTrue(app.staticTexts["Conditions d’accès, Données fictives"].waitForExistence(timeout: 10))
    }

    @MainActor
    private func waitUntilStill(_ element: XCUIElement) {
        var frame = CGRect.null
        for _ in 0..<10 where element.frame != frame {
            frame = element.frame
            RunLoop.current.run(until: .now + 0.7)
        }
    }

    @MainActor
    private func resultCount(in app: XCUIApplication) -> XCUIElement {
        app.staticTexts.matching(NSPredicate(format: "label MATCHES '[0-9]+ destinations?'")).firstMatch
    }
}
