// IrbisENT/Views/Components/PaywallView.swift

import SwiftUI
import StoreKit

struct PaywallView: View {
    var reason: String? = nil
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var subscription: SubscriptionService
    @State private var selectedProductID = AppConfig.productQuarterly

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {

                // ── Header ────────────────────────────────────────────────
                VStack(spacing: 8) {
                    Text("🐆")
                        .font(.system(size: 60))
                        .padding(.top, 24)

                    Text("Ирбис Premium")
                        .font(.custom("Helvetica Neue", size: 26).bold())

                    if let r = reason {
                        Text("🔒 \(r)")
                            .font(.subheadline.bold())
                            .foregroundColor(.irbisIndigo)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 6)
                            .background(Color.irbisIndigo.opacity(0.1))
                            .cornerRadius(20)
                    }
                }

                // ── Comparison ────────────────────────────────────────────
                HStack(alignment: .top, spacing: 12) {
                    FeatureColumn(
                        title: "Бесплатно",
                        color: .secondary,
                        features: [
                            "История Казахстана",
                            "Всемирная история",
                            "Матграмотность",
                            "5 жизней",
                            "Базовый прогноз",
                        ],
                        isPremium: false
                    )
                    FeatureColumn(
                        title: "✨ Premium",
                        color: .irbisIndigo,
                        features: [
                            "Все 10+ предметов",
                            "Биология, Химия, Физика",
                            "Безлимитные жизни ♾️",
                            "Симулятор ЕНТ",
                            "Без рекламы",
                            "Калькулятор грантов PRO",
                        ],
                        isPremium: true
                    )
                }
                .padding(.horizontal)

                // ── Benefits row ──────────────────────────────────────────
                HStack(spacing: 0) {
                    BenefitItem(emoji: "❤️", label: "Безлимит\nжизней")
                    BenefitItem(emoji: "⚡", label: "Все\nпредметы")
                    BenefitItem(emoji: "📊", label: "Симулятор\nЕНТ")
                    BenefitItem(emoji: "🚫", label: "Без\nрекламы")
                }
                .padding(.horizontal)

                // ── Plan cards ────────────────────────────────────────────
                VStack(spacing: 10) {
                    if subscription.products.isEmpty {
                        ProgressView("Загружаем...")
                    } else {
                        ForEach(subscription.products) { product in
                            PlanCard(
                                product: product,
                                isSelected: selectedProductID == product.id,
                                isPopular: product.id == AppConfig.productQuarterly
                            )
                            .onTapGesture { selectedProductID = product.id }
                        }
                    }
                }
                .padding(.horizontal)

                // ── Error ─────────────────────────────────────────────────
                if let err = subscription.purchaseError {
                    Text(err)
                        .font(.caption.bold())
                        .foregroundColor(.red)
                        .padding(.horizontal)
                }

                // ── CTA ───────────────────────────────────────────────────
                Button {
                    guard let product = subscription.products.first(where: { $0.id == selectedProductID })
                    else { return }
                    Task { await subscription.purchase(product) }
                } label: {
                    HStack {
                        if subscription.isLoading {
                            ProgressView().tint(.white)
                        } else {
                            Text("Получить Premium ✨")
                                .font(.headline.bold())
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 54)
                    .background(
                        LinearGradient(colors: [.irbisIndigo, Color(red: 0.49, green: 0.28, blue: 0.93)],
                                       startPoint: .leading, endPoint: .trailing)
                    )
                    .foregroundColor(.white)
                    .cornerRadius(16)
                    .shadow(color: .irbisIndigo.opacity(0.35), radius: 8, y: 4)
                }
                .disabled(subscription.isLoading)
                .padding(.horizontal)

                // ── Restore + fine print ──────────────────────────────────
                Button("Восстановить покупки") {
                    Task { await subscription.restorePurchases() }
                }
                .font(.footnote)
                .foregroundColor(.secondary)

                Text("Отмена в любой момент до произведённой оплаты.\nПодписка не продлевается автоматически.")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
                    .padding(.bottom, 32)
            }
        }
        .background(Color.irbisBg.ignoresSafeArea())
        .onChange(of: subscription.isPremium) { premium in
            if premium { dismiss() }
        }
    }
}

// ─── Sub-views ─────────────────────────────────────────────────────────────

private struct FeatureColumn: View {
    let title: String
    let color: Color
    let features: [String]
    let isPremium: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.caption.bold())
                .foregroundColor(color)

            ForEach(features, id: \.self) { f in
                HStack(spacing: 6) {
                    Image(systemName: isPremium ? "star.fill" : "checkmark")
                        .font(.caption2)
                        .foregroundColor(isPremium ? .irbisGold : .secondary)
                    Text(f)
                        .font(.caption)
                        .foregroundColor(isPremium ? .primary : .secondary)
                }
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(isPremium ? Color.irbisIndigo.opacity(0.06) : Color.gray.opacity(0.05))
        .cornerRadius(16)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(isPremium ? Color.irbisIndigo.opacity(0.3) : Color.clear, lineWidth: 1)
        )
    }
}

private struct BenefitItem: View {
    let emoji: String
    let label: String

    var body: some View {
        VStack(spacing: 4) {
            Text(emoji)
                .font(.system(size: 24))
            Text(label)
                .font(.system(size: 9, weight: .bold))
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
    }
}

private struct PlanCard: View {
    let product: Product
    let isSelected: Bool
    let isPopular: Bool

    var body: some View {
        ZStack(alignment: .top) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(planLabel)
                        .font(.subheadline.bold())
                    Text(product.displayPrice)
                        .font(.title3.bold())
                        .foregroundColor(.primary)
                }

                Spacer()

                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.irbisIndigo)
                        .font(.title3)
                }
            }
            .padding(16)
            .background(isSelected ? Color.irbisIndigo.opacity(0.08) : Color.white)
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(isSelected ? Color.irbisIndigo : Color.gray.opacity(0.2), lineWidth: 2)
            )

            // Popular badge
            if isPopular {
                Text("Самый популярный 🔥")
                    .font(.system(size: 10, weight: .black))
                    .foregroundColor(.white)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(Color.irbisIndigo)
                    .cornerRadius(20)
                    .offset(y: -11)
            }
        }
        .padding(.top, isPopular ? 10 : 0)
    }

    private var planLabel: String {
        switch product.id {
        case AppConfig.productMonthly:   return "1 месяц"
        case AppConfig.productQuarterly: return "3 месяца"
        case AppConfig.productYearly:    return "1 год"
        default: return product.displayName
        }
    }
}

#Preview {
    PaywallView(reason: "Биология — только Premium")
        .environmentObject(SubscriptionService.shared)
}
