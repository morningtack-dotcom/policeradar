import SwiftUI

extension Color {
    init(hex: String) {
        let scanner = Scanner(string: hex.trimmingCharacters(in: CharacterSet(charactersIn: "#")))
        var rgbValue: UInt64 = 0
        scanner.scanHexInt64(&rgbValue)
        let r = Double((rgbValue & 0xFF0000) >> 16) / 255
        let g = Double((rgbValue & 0x00FF00) >> 8) / 255
        let b = Double(rgbValue & 0x0000FF) / 255
        self.init(red: r, green: g, blue: b)
    }
}

/// Цветовая палитра "Police Radar" — см. дизайн-гайд (бело-синяя, служебная стилистика).
enum PRColor {
    static let backgroundLight = Color(hex: "F4F6F9")
    static let backgroundDark = Color(hex: "0A1128")
    static let primaryBlue = Color(hex: "0B3D91")
    static let secondaryBlue = Color(hex: "1E63E9")
    static let alertRed = Color(hex: "E63946")
    static let successGreen = Color(hex: "2A9D6F")
    static let textPrimary = Color(hex: "1B1F27")
    static let textSecondary = Color(hex: "6B7280")

    static let levelGray = Color(hex: "9CA3AF")
    static let levelGreen = Color(hex: "2A9D6F")
    static let levelBlue = Color(hex: "1E63E9")
    static let levelPurple = Color(hex: "6D28D9")
    static let levelGold = Color(hex: "D4AF37")
}
