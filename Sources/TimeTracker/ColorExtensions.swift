import SwiftUI

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }

    static let modernBlue = Color(hex: "2E3A59")    // 深蓝
    static let modernTeal = Color(hex: "6BCB77")    // 鲜绿
    static let modernGreen = Color(hex: "A2D9A4")   // 浅绿
    static let modernOrange = Color(hex: "FF9F43")  // 橙色
    static let modernGray = Color(hex: "E0E0E0")    // 浅灰
    static let modernText = Color(hex: "333333")    // 深灰文字

    static let morandiIndigo = Color(hex: "6366F1")
    static let morandiTeal = Color(hex: "14B8A6")
    static let morandiOrange = Color(hex: "F59E0B")
    static let morandiMint = Color(hex: "10B981")
    static let morandiGray = Color(hex: "94A3B8")
    static let morandiBackground = Color(hex: "F8FAFC")

    static let systemBackground = Color(hex: "FFFFFF")
}