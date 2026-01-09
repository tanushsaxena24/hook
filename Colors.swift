//
//  Colors.swift
//  hook
//
//  Color scheme based on the provided design
//

import SwiftUI

extension Color {
    // Hex color initializer
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 6: // RGB (no alpha)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
    
    // Main brand color - dark blue background
    static let hookPrimary = Color(hex: "06387b")
    
    // Accent color for buttons and selections
    static let hookAccent = Color(hex: "788ca6")
    
    // Legacy colors (kept for compatibility)
    static let hookDarkBlue = hookPrimary
    static let hookOrange = hookAccent
    static let hookLightBlue = Color(red: 0.7, green: 0.8, blue: 0.9)
    static let hookMediumBlue = Color(red: 0.5, green: 0.6, blue: 0.75)
    static let hookBlack = Color.black
    
    // For text on colored backgrounds
    static let hookTextOnDark = Color.white
    static let hookTextOnLight = hookPrimary
}
