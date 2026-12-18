//
//  Theme.swift
//  optofusion 2
//
//  Brand colors, price formatting and shared view styles.
//

import SwiftUI

extension Color {
    init(hex: String) {
        let cleaned = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var value: UInt64 = 0
        Scanner(string: cleaned).scanHexInt64(&value)
        let r, g, b: Double
        if cleaned.count == 6 {
            r = Double((value >> 16) & 0xFF) / 255
            g = Double((value >> 8) & 0xFF) / 255
            b = Double(value & 0xFF) / 255
        } else {
            r = 0
            g = 0
            b = 0
        }
        self.init(red: r, green: g, blue: b)
    }

    // Brand
    static let brandNavy = Color(hex: "162A5A")
    static let brandBlue = Color(hex: "2563EB")
    static let brandOrange = Color(hex: "F58220")
    static let brandGreen = Color(hex: "16A34A")
    static let brandStars = Color(hex: "F59E0B")

    // Surfaces & text
    static let brandBackground = Color(hex: "F6F8FB")
    static let brandImageBackground = Color(hex: "EEF1F6")
    static let textMuted = Color(hex: "6B7280")
}

enum PriceFormatter {
    static func rupee(_ value: Int) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.locale = Locale(identifier: "en_IN")
        let digits = formatter.string(from: NSNumber(value: value)) ?? "\(value)"
        return "₹" + digits
    }
}

struct CardStyle: ViewModifier {
    var radius: CGFloat = 18

    func body(content: Content) -> some View {
        content
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
            .shadow(color: Color.brandNavy.opacity(0.07), radius: 14, x: 0, y: 6)
    }
}

extension View {
    func cardStyle(radius: CGFloat = 18) -> some View {
        modifier(CardStyle(radius: radius))
    }
}

struct PrimaryButtonStyle: ButtonStyle {
    var color: Color = .brandNavy
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 16, weight: .bold, design: .rounded))
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 15)
            .background(color.opacity(configuration.isPressed ? 0.85 : 1), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .opacity(isEnabled ? 1 : 0.45)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}
