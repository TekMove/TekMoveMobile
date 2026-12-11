import SwiftUI

extension Color {
    nonisolated init(hex: UInt32) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: 1
        )
    }
}

nonisolated enum Palette {
    static let background = Color(hex: 0xFFFFFF)
    static let surface = Color(hex: 0xF5F6F8)
    static let navy = Color(hex: 0x0F2A43)
    static let text = Color(hex: 0x101828)
    static let textSecondary = Color(hex: 0x475467)
    static let textSubtle = Color(hex: 0x5B6472)
    static let primary = Color(hex: 0xC2410C)
    static let primaryText = Color(hex: 0xB83A0B)
    static let primaryPressed = Color(hex: 0x9A3412)
    static let borderControl = Color(hex: 0x667085)
    static let borderDecorative = Color(hex: 0xD0D5DD)
    static let focus = Color(hex: 0x1D4ED8)
    static let error = Color(hex: 0xB42318)
    static let success = Color(hex: 0x067647)
    static let fictionBackground = Color(hex: 0xFDEBD9)
    static let fictionText = Color(hex: 0x7A2E0E)
    static let onNavy = Color(hex: 0xFFFFFF)
    static let onNavyMuted = Color(hex: 0xCBD5E1)
    static let accentOnNavy = Color(hex: 0xFDBA74)
}
