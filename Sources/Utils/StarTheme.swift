import SwiftUI

// MARK: - 星格图谱 设计系统
enum StarTheme {
    static let primaryPurple = Color(hex: "6C3CFC")
    static let primaryBlue = Color(hex: "4A6CF7")
    static let deepNavy = Color(hex: "0F0C29")
    static let deepPurple = Color(hex: "1A103C")
    static let midnightBlue = Color(hex: "1E1B4B")
    static let gold = Color(hex: "F5D36B")
    static let goldLight = Color(hex: "FCEABB")
    static let roseGold = Color(hex: "E8B4B8")
    static let successGreen = Color(hex: "4ADE80")
    static let warningOrange = Color(hex: "FB923C")
    static let errorRed = Color(hex: "F87171")
    static let infoCyan = Color(hex: "67E8F9")
    static let textPrimary = Color.white
    static let textSecondary = Color.white.opacity(0.7)
    static let textTertiary = Color.white.opacity(0.45)
    static let cardBackground = Color.white.opacity(0.08)
    static let cardBorder = Color.white.opacity(0.12)
    static let cardGlow = Color(hex: "6C3CFC").opacity(0.3)
    
    static let backgroundGradient = LinearGradient(colors: [deepNavy, deepPurple, midnightBlue], startPoint: .topLeading, endPoint: .bottomTrailing)
    static let cardGradient = LinearGradient(colors: [Color.white.opacity(0.1), Color.white.opacity(0.04)], startPoint: .topLeading, endPoint: .bottomTrailing)
    static let goldGradient = LinearGradient(colors: [gold, goldLight, gold], startPoint: .leading, endPoint: .trailing)
    static let purpleGlow = RadialGradient(colors: [Color(hex: "6C3CFC").opacity(0.15), Color.clear], center: .center, startRadius: 50, endRadius: 300)
    
    static let cornerRadiusSmall: CGFloat = 12
    static let cornerRadiusMedium: CGFloat = 20
    static let cornerRadiusLarge: CGFloat = 28
    static let springAnimation = Animation.spring(response: 0.5, dampingFraction: 0.7, blendDuration: 0.3)
    static let smoothAnimation = Animation.easeInOut(duration: 0.35)
    
    static func titleFont(size: CGFloat = 28) -> Font { .system(size: size, weight: .bold, design: .rounded) }
    static func headlineFont(size: CGFloat = 18) -> Font { .system(size: size, weight: .semibold, design: .rounded) }
    static func bodyFont(size: CGFloat = 15) -> Font { .system(size: size, weight: .regular, design: .rounded) }
    static func captionFont(size: CGFloat = 12) -> Font { .system(size: size, weight: .medium, design: .rounded) }
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let r, g, b, a: UInt64
        switch hex.count {
        case 6: (r, g, b, a) = ((int >> 16) & 0xFF, (int >> 8) & 0xFF, int & 0xFF, 255)
        case 8: (r, g, b, a) = ((int >> 24) & 0xFF, (int >> 16) & 0xFF, (int >> 8) & 0xFF, int & 0xFF)
        default: (r, g, b, a) = (0, 0, 0, 255)
        }
        self.init(.sRGB, red: Double(r) / 255, green: Double(g) / 255, blue: Double(b) / 255, opacity: Double(a) / 255)
    }
}

struct CardStyle: ViewModifier {
    var cornerRadius: CGFloat = StarTheme.cornerRadiusMedium
    func body(content: Content) -> some View {
        content.background(StarTheme.cardGradient).overlay(RoundedRectangle(cornerRadius: cornerRadius).stroke(StarTheme.cardBorder, lineWidth: 1)).cornerRadius(cornerRadius)
    }
}

struct GlowCardStyle: ViewModifier {
    func body(content: Content) -> some View {
        content.background(StarTheme.cardGradient).overlay(RoundedRectangle(cornerRadius: StarTheme.cornerRadiusMedium).stroke(StarTheme.cardBorder, lineWidth: 1)).cornerRadius(StarTheme.cornerRadiusMedium).shadow(color: StarTheme.cardGlow, radius: 15, x: 0, y: 5)
    }
}

extension View {
    func cardStyle() -> some View { modifier(CardStyle()) }
    func glowCardStyle() -> some View { modifier(GlowCardStyle()) }
}
