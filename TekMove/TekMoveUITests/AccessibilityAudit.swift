import XCTest

extension XCTestCase {
    @MainActor
    func auditCurrentScreen(
        of app: XCUIApplication, toleratesUnnamedContrastUnderTabBar: Bool = false, showsMap: Bool = false
    ) throws {
        let tabBar = app.tabBars.firstMatch
        let fadeZone = tabBar.exists ? tabBar.frame.insetBy(dx: 0, dy: -24).offsetBy(dx: 0, dy: -24) : .null
        var report: [String] = []
        let stopsOnFailure = !continueAfterFailure
        continueAfterFailure = true
        defer {
            continueAfterFailure = !stopsOnFailure
            let attachment = XCTAttachment(string: report.isEmpty ? "Aucun problème" : report.joined(separator: "\n"))
            attachment.name = "Audit d’accessibilité"
            attachment.lifetime = .keepAlways
            add(attachment)
        }
        try app.performAccessibilityAudit { issue in
            let element = issue.element
            let ignored: Bool
            let reason: String
            if issue.auditType == .contrast, let element, element.frame.intersects(fadeZone) {
                ignored = true
                reason = "ignoré, sous la barre d’onglets translucide"
            } else if issue.auditType == .contrast, element == nil, toleratesUnnamedContrastUnderTabBar {
                ignored = true
                reason = "ignoré, texte d’une ligne partiellement masquée par la barre d’onglets"
            } else if issue.auditType == .hitRegion, element == nil, showsMap {
                ignored = true
                reason = "ignoré, lien légal affiché par Apple Plans"
            } else {
                ignored = false
                reason = "à corriger"
            }
            report.append(
                "\(reason) : \(issue.compactDescription) : \(element?.label ?? "élément sans nom") \(element.map { NSCoder.string(for: $0.frame) } ?? "")"
            )
            return ignored
        }
    }
}
