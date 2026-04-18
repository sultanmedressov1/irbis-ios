// IrbisENT/Views/Components/MascotView.swift

import SwiftUI

enum MascotState {
    case encouraging, thinking, proud, sad, idle

    var message: String {
        switch self {
        case .encouraging: return "Ты справишься! Каждый шаг — победа! 🏆"
        case .thinking:    return "Подумай хорошенько... ты знаешь это! 🤔"
        case .proud:       return "Вот это ДА! Ты просто огонь! 🔥"
        case .sad:         return "Не переживай! Ошибки — это опыт. 📖"
        case .idle:        return "Привет! Готов учиться сегодня? 📚"
        }
    }

    var emoji: String {
        switch self {
        case .proud:  return "🌟"
        case .sad:    return "📖"
        default:      return "💪"
        }
    }
}

struct MascotView: View {
    var state: MascotState = .idle
    var customMessage: String? = nil

    @State private var bounce = false

    var body: some View {
        HStack(alignment: .bottom, spacing: 12) {
            // Speech bubble
            VStack(alignment: .leading) {
                Text(customMessage ?? state.message)
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(.primary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(Color.white)
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.irbisIndigo.opacity(0.15), lineWidth: 1)
            )
            .shadow(color: .black.opacity(0.06), radius: 6, y: 3)
            .frame(maxWidth: 200)

            // Snow leopard avatar
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color(red: 0.95, green: 0.96, blue: 0.98),
                                     Color(red: 0.88, green: 0.9, blue: 0.95)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 64, height: 64)
                    .shadow(color: Color.neuDark, radius: 4, x: 3, y: 3)
                    .shadow(color: Color.neuLight, radius: 4, x: -3, y: -3)

                Text("🐆")
                    .font(.system(size: 36))
            }
            .offset(y: bounce ? -6 : 0)
            .animation(
                Animation.easeInOut(duration: 1.5).repeatForever(autoreverses: true),
                value: bounce
            )
            .onAppear { bounce = true }
        }
    }
}

#Preview {
    VStack(spacing: 20) {
        MascotView(state: .encouraging)
        MascotView(state: .proud)
        MascotView(state: .sad)
    }
    .padding()
    .background(Color.irbisBg)
}
