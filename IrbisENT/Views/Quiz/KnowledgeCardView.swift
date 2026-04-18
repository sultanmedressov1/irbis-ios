// IrbisENT/Views/Quiz/KnowledgeCardView.swift

import SwiftUI

struct KnowledgeCardView: View {
    let question: QuestionItem
    @Binding var isShowing: Bool
    let onDismiss: () -> Void

    var body: some View {
        ZStack(alignment: .bottom) {
            // Dimmed background
            Color.black.opacity(0.4)
                .ignoresSafeArea()
                .onTapGesture {} // absorb taps

            VStack(spacing: 0) {
                // Handle
                Capsule()
                    .fill(Color.gray.opacity(0.3))
                    .frame(width: 40, height: 5)
                    .padding(.top, 12)
                    .padding(.bottom, 16)

                ScrollView {
                    VStack(spacing: 16) {

                        // Header
                        HStack(spacing: 10) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color.red.opacity(0.12))
                                    .frame(width: 36, height: 36)
                                Text("❌").font(.system(size: 18))
                            }
                            VStack(alignment: .leading) {
                                Text("Неправильно")
                                    .font(.headline.bold())
                                Text("Правильный ответ:")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            Spacer()
                            Button {
                                withAnimation(.spring()) {
                                    isShowing = false
                                    onDismiss()
                                }
                            } label: {
                                Image(systemName: "xmark")
                                    .font(.caption.bold())
                                    .frame(width: 28, height: 28)
                                    .background(Color.gray.opacity(0.1))
                                    .cornerRadius(14)
                                    .foregroundColor(.secondary)
                            }
                        }

                        // Correct answer
                        HStack(spacing: 8) {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(.irbisSuccess)
                            Text(question.options[question.correct])
                                .font(.subheadline.bold())
                                .foregroundColor(Color(red: 0.13, green: 0.55, blue: 0.31))
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(14)
                        .background(Color.irbisSuccess.opacity(0.08))
                        .cornerRadius(14)
                        .overlay(
                            RoundedRectangle(cornerRadius: 14)
                                .stroke(Color.irbisSuccess.opacity(0.3), lineWidth: 1)
                        )

                        // Explanation
                        VStack(alignment: .leading, spacing: 8) {
                            Label("Объяснение от Алана", systemImage: "lightbulb.fill")
                                .font(.caption.bold())
                                .foregroundColor(.irbisIndigo)
                            Text(question.explanation)
                                .font(.subheadline)
                                .foregroundColor(.primary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(14)
                        .background(Color.irbisIndigo.opacity(0.06))
                        .cornerRadius(14)

                        // Conspectus
                        if !question.conspectus.isEmpty {
                            VStack(alignment: .leading, spacing: 8) {
                                Label("📋 Конспект", systemImage: "doc.text.fill")
                                    .font(.caption.bold())
                                    .foregroundColor(.orange)
                                Text(question.conspectus)
                                    .font(.system(.caption, design: .monospaced))
                                    .foregroundColor(.primary)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(14)
                            .background(Color.orange.opacity(0.06))
                            .cornerRadius(14)
                            .overlay(
                                RoundedRectangle(cornerRadius: 14)
                                    .stroke(Color.orange.opacity(0.25), lineWidth: 1)
                            )
                        }

                        // CTA
                        Button {
                            withAnimation(.spring()) {
                                isShowing = false
                                onDismiss()
                            }
                        } label: {
                            Text("Понял, продолжить! 💪")
                                .font(.headline.bold())
                                .frame(maxWidth: .infinity)
                                .frame(height: 52)
                                .background(Color.irbisIndigo)
                                .foregroundColor(.white)
                                .cornerRadius(16)
                                .shadow(color: .irbisIndigo.opacity(0.3), radius: 6, y: 3)
                        }
                        .padding(.bottom, 8)
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 16)
                }
            }
            .background(Color.white)
            .cornerRadius(28, corners: [.topLeft, .topRight])
            .shadow(color: .black.opacity(0.15), radius: 20, y: -4)
        }
        .ignoresSafeArea(edges: .bottom)
    }
}

// ─── Corner radius helper ──────────────────────────────────────────────────

extension View {
    func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape(RoundedCorner(radius: radius, corners: corners))
    }
}

struct RoundedCorner: Shape {
    var radius: CGFloat = 0
    var corners: UIRectCorner = .allCorners

    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
        )
        return Path(path.cgPath)
    }
}
