import SwiftUI

// MARK: - App identity
enum AppInfo {
    // Display name is a single constant so it can be rebranded in one place.
    static let name = "Cineo"
    static let tagline = "Your XEV 9e, beautifully."
    static let creator = "Crafted by Adarsh"
    static let version = "1.0.0"
    static let bundleId = "com.cobradarsh.cineo"
    // The official app we hand off to for authorized live commands.
    static let me4uAppStoreURL = "https://apps.apple.com/in/app/me4u-mahindra-esuv-for-you/id6739521743"
}

// MARK: - Palette (cinematic dark, Satin White + Cineluxe champagne)
enum Palette {
    // Backgrounds
    static let bg0      = Color(hex: 0x070809)   // deepest
    static let bg1      = Color(hex: 0x0D0F12)
    static let bg2      = Color(hex: 0x15181D)
    static let surface  = Color(hex: 0x16191F)
    static let surfaceHi = Color(hex: 0x1E222A)

    // Hairlines / strokes
    static let stroke    = Color.white.opacity(0.08)
    static let strokeHi  = Color.white.opacity(0.16)

    // Text
    static let ink       = Color(hex: 0xF4F6FA)
    static let inkSoft   = Color(hex: 0xA7AEBA)
    static let inkFaint  = Color(hex: 0x6B727E)

    // Accents
    static let platinum  = Color(hex: 0xE9EDF2)   // Satin White
    static let gold      = Color(hex: 0xCBAE79)   // Cineluxe champagne
    static let goldSoft  = Color(hex: 0xE4D4AE)
    static let ev        = Color(hex: 0x37E0A6)   // charge / healthy
    static let evDeep    = Color(hex: 0x12B98A)
    static let warn      = Color(hex: 0xF2B24B)
    static let danger    = Color(hex: 0xFF5A6E)
    static let info      = Color(hex: 0x5AA8FF)

    // Charge ring gradient
    static let chargeGrad = LinearGradient(
        colors: [Color(hex: 0x12B98A), Color(hex: 0x37E0A6), Color(hex: 0x9BF4CF)],
        startPoint: .leading, endPoint: .trailing)
    static let goldGrad = LinearGradient(
        colors: [Color(hex: 0xB9975A), Color(hex: 0xE4D4AE), Color(hex: 0xC8A96A)],
        startPoint: .topLeading, endPoint: .bottomTrailing)
    static let platinumGrad = LinearGradient(
        colors: [Color(hex: 0xFFFFFF), Color(hex: 0xC9D0DA)],
        startPoint: .top, endPoint: .bottom)
}

// MARK: - Background scene used behind every screen
struct AppBackground: View {
    var glow: Color = Palette.gold
    var body: some View {
        ZStack {
            LinearGradient(colors: [Palette.bg1, Palette.bg0],
                           startPoint: .top, endPoint: .bottom)
            RadialGradient(colors: [glow.opacity(0.14), .clear],
                           center: .topTrailing, startRadius: 10, endRadius: 520)
            RadialGradient(colors: [Palette.info.opacity(0.06), .clear],
                           center: .bottomLeading, startRadius: 10, endRadius: 480)
        }
        .ignoresSafeArea()
    }
}

// MARK: - Typography (Oxanium for numerals/headings, SF for body)
enum Font2 {
    static func display(_ size: CGFloat) -> Font { .custom("Oxanium-Bold", size: size) }
    static func num(_ size: CGFloat) -> Font { .custom("Oxanium-Bold", size: size) }
    static func numMed(_ size: CGFloat) -> Font { .custom("Oxanium-Medium", size: size) }
    static func label(_ size: CGFloat) -> Font { .custom("Oxanium-Medium", size: size) }
    static func body(_ size: CGFloat) -> Font { .custom("Oxanium-Regular", size: size) }
}

extension Text {
    func kicker() -> some View {
        self.font(Font2.label(11))
            .tracking(2.2)
            .foregroundStyle(Palette.inkFaint)
            .textCase(.uppercase)
    }
}

// MARK: - Card / surface styling
struct GlassCard: ViewModifier {
    var padding: CGFloat = 18
    var radius: CGFloat = 26
    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .fill(Palette.surface.opacity(0.72))
                    .background(
                        RoundedRectangle(cornerRadius: radius, style: .continuous)
                            .fill(.ultraThinMaterial.opacity(0.35))
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .strokeBorder(
                        LinearGradient(colors: [Color.white.opacity(0.16), Color.white.opacity(0.03)],
                                       startPoint: .top, endPoint: .bottom),
                        lineWidth: 1)
            )
            .shadow(color: .black.opacity(0.45), radius: 22, x: 0, y: 14)
    }
}

extension View {
    func glassCard(padding: CGFloat = 18, radius: CGFloat = 26) -> some View {
        modifier(GlassCard(padding: padding, radius: radius))
    }
}

// MARK: - Color hex helper
extension Color {
    init(hex: UInt32, alpha: Double = 1) {
        self.init(.sRGB,
                  red: Double((hex >> 16) & 0xFF) / 255,
                  green: Double((hex >> 8) & 0xFF) / 255,
                  blue: Double(hex & 0xFF) / 255,
                  opacity: alpha)
    }
}
