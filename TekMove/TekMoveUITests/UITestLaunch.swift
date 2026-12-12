import XCTest

enum UITestLaunch {
    static let unreachableAPI = "http://127.0.0.1:9"

    static var livePassword: String {
        ProcessInfo.processInfo.environment["TEKMOVE_UITEST_PASSWORD"] ?? ""
    }

    @MainActor
    static func app(api: String = unreachableAPI) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-reset-state"]
        app.launchEnvironment["TEKMOVE_API_BASE_URL"] = api
        return app
    }

    @MainActor
    static func liveApp() throws -> XCUIApplication {
        guard let api = ProcessInfo.processInfo.environment["TEKMOVE_UITEST_API"], !api.isEmpty else {
            throw XCTSkip("Définissez TEKMOVE_UITEST_API (URL d’un back-end lancé) pour exécuter ces tests.")
        }
        return app(api: api)
    }
}

extension XCUIApplication {
    @MainActor
    func openTab(_ label: String, file: StaticString = #filePath, line: UInt = #line) {
        let tab = tabBars.buttons[label]
        XCTAssertTrue(tab.waitForExistence(timeout: 20), file: file, line: line)
        for _ in 0..<3 where !tab.isSelected {
            tab.tap()
            _ = tab.wait(for: \.isSelected, toEqual: true, timeout: 5)
        }
        XCTAssertTrue(tab.isSelected, "L’onglet « \(label) » n’a pas pu être ouvert.", file: file, line: line)
    }
}
