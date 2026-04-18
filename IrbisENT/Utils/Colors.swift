// IrbisENT/Utils/Colors.swift

import SwiftUI

extension Color {
    // ─── Brand ─────────────────────────────────────────────────────────────
    static let irbisIndigo  = Color(red: 79/255,  green: 70/255,  blue: 229/255)  // #4F46E5
    static let irbisGold    = Color(red: 250/255, green: 204/255, blue: 21/255)   // #FACC15
    static let irbisSuccess = Color(red: 34/255,  green: 197/255, blue: 94/255)   // #22C55E
    static let irbisError   = Color(red: 239/255, green: 68/255,  blue: 68/255)   // #EF4444
    static let irbisBg      = Color(red: 241/255, green: 245/255, blue: 249/255)  // #F1F5F9

    // ─── Neumorphic shadows ─────────────────────────────────────────────────
    static let neuLight = Color.white
    static let neuDark  = Color(red: 209/255, green: 217/255, blue: 230/255)     // #D1D9E6

    // ─── Subject gradients ──────────────────────────────────────────────────
    static let kazHistStart  = Color(red: 250/255, green: 204/255, blue: 21/255)
    static let kazHistEnd    = Color(red: 245/255, green: 158/255, blue: 11/255)
    static let worldHistStart = Color(red: 59/255,  green: 130/255, blue: 246/255)
    static let worldHistEnd   = Color(red: 29/255,  green: 78/255,  blue: 216/255)
    static let mathStart     = Color(red: 139/255, green: 92/255,  blue: 246/255)
    static let mathEnd       = Color(red: 109/255, green: 40/255,  blue: 217/255)
    static let bioStart      = Color(red: 34/255,  green: 197/255, blue: 94/255)
    static let bioEnd        = Color(red: 21/255,  green: 128/255, blue: 61/255)
    static let chemStart     = Color(red: 249/255, green: 115/255, blue: 22/255)
    static let chemEnd       = Color(red: 194/255, green: 65/255,  blue: 12/255)
    static let physStart     = Color(red: 14/255,  green: 165/255, blue: 233/255)
    static let physEnd       = Color(red: 3/255,   green: 105/255, blue: 161/255)
}

// ─── Neumorphic card modifier ──────────────────────────────────────────────

struct NeuCardStyle: ViewModifier {
    var cornerRadius: CGFloat = 20

    func body(content: Content) -> some View {
        content
            .background(Color.white)
            .cornerRadius(cornerRadius)
            .shadow(color: Color.neuDark, radius: 6, x: 4, y: 4)
            .shadow(color: Color.neuLight, radius: 6, x: -4, y: -4)
    }
}

extension View {
    func neuCard(cornerRadius: CGFloat = 20) -> some View {
        modifier(NeuCardStyle(cornerRadius: cornerRadius))
    }
}

// ─── Subject gradient helper ───────────────────────────────────────────────

func subjectGradient(for id: String) -> LinearGradient {
    let colors: [Color] = {
        switch id {
        case "kaz-hist":   return [.kazHistStart,   .kazHistEnd]
        case "world-hist": return [.worldHistStart,  .worldHistEnd]
        case "math":       return [.mathStart,       .mathEnd]
        case "biology":    return [.bioStart,        .bioEnd]
        case "chemistry":  return [.chemStart,       .chemEnd]
        case "physics":    return [.physStart,       .physEnd]
        default:           return [.irbisIndigo,     Color(red: 99/255, green: 102/255, blue: 241/255)]
        }
    }()
    return LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing)
}

func subjectEmoji(for id: String) -> String {
    switch id {
    case "kaz-hist":   return "🏰"
    case "world-hist": return "🌍"
    case "math":       return "📐"
    case "biology":    return "🧬"
    case "chemistry":  return "⚗️"
    case "physics":    return "⚡"
    case "reading":    return "📖"
    default:           return "📚"
    }
}
