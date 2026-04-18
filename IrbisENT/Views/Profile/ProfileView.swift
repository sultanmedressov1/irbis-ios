// IrbisENT/Views/Profile/ProfileView.swift

import SwiftUI

struct ProfileView: View {
    @EnvironmentObject var store:    GameStore
    @EnvironmentObject var sub:      SubscriptionService
    @EnvironmentObject var supabase: SupabaseService

    @State private var showAuth     = false
    @State private var showPaywall  = false
    @State private var showReset    = false
    @State private var expandedWA: String? = nil

    var displayName: String {
        guard let user = supabase.currentUser else { return "Гость" }
        if let name = user.userMetadata?.fullName, !name.isEmpty { return name.split(separator: " ").first.map(String.init) ?? name }
        if let email = user.email {
            return email.hasSuffix("@irbis.kz")
                ? String(email.dropLast("@irbis.kz".count))
                : String(email.split(separator: "@").first ?? "")
        }
        return "Пользователь"
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {

                    // ── User card ─────────────────────────────────────────
                    userCard
                        .padding(.horizontal)

                    // ── Subscription ──────────────────────────────────────
                    subscriptionCard
                        .padding(.horizontal)

                    // ── Mascot ────────────────────────────────────────────
                    HStack {
                        MascotView(
                            state: store.wrongAnswers.isEmpty ? .proud : .encouraging,
                            customMessage: store.wrongAnswers.isEmpty
                                ? "Ошибок нет! Продолжай так держать! 🏆"
                                : "\(store.wrongAnswers.count) ошибок ждут повторения! 📚"
                        )
                        Spacer()
                    }
                    .padding(.horizontal)

                    // ── Badges ────────────────────────────────────────────
                    badgesSection
                        .padding(.horizontal)

                    // ── Wrong answers archive ─────────────────────────────
                    wrongAnswersSection
                        .padding(.horizontal)

                    // ── Settings ──────────────────────────────────────────
                    settingsSection
                        .padding(.horizontal)

                    Text("Ирбис ЕНТ v1.0 · Казахстан 🇰🇿")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                        .padding(.bottom, 40)
                }
                .padding(.vertical)
            }
            .background(Color.irbisBg.ignoresSafeArea())
            .navigationTitle("Профиль 👤")
        }
        .withAdBanner()
        .sheet(isPresented: $showAuth)    { AuthView() }
        .sheet(isPresented: $showPaywall) { PaywallView() }
        .alert("Сбросить прогресс?", isPresented: $showReset) {
            Button("Отмена", role: .cancel) {}
            Button("Сбросить", role: .destructive) { store.resetAll() }
        } message: {
            Text("Весь XP, серии и пройденные темы будут удалены.")
        }
    }

    // ─── User card ────────────────────────────────────────────────────────

    private var userCard: some View {
        VStack(spacing: 0) {
            if supabase.currentUser == nil {
                Button { showAuth = true } label: {
                    HStack(spacing: 14) {
                        Image(systemName: "person.crop.circle.badge.plus")
                            .font(.system(size: 32))
                            .foregroundColor(.irbisIndigo)
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Войти в аккаунт")
                                .font(.headline.bold())
                                .foregroundColor(.irbisIndigo)
                            Text("Прогресс сохранится в облаке")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        Spacer()
                        Image(systemName: "chevron.right")
                            .foregroundColor(.secondary)
                    }
                    .padding(18)
                    .background(Color.irbisIndigo.opacity(0.07))
                    .cornerRadius(20)
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(Color.irbisIndigo.opacity(0.2), lineWidth: 1)
                    )
                }
            } else {
                HStack(spacing: 14) {
                    // Avatar
                    ZStack {
                        Circle()
                            .fill(
                                LinearGradient(colors: [.irbisIndigo, Color(red: 0.49, green: 0.28, blue: 0.93)],
                                               startPoint: .topLeading, endPoint: .bottomTrailing)
                            )
                            .frame(width: 56, height: 56)
                        Text(String(displayName.prefix(1)).uppercased())
                            .font(.title2.bold())
                            .foregroundColor(.white)
                    }
                    VStack(alignment: .leading, spacing: 4) {
                        Text(displayName)
                            .font(.headline.bold())
                        Text(supabase.currentUser?.email?.hasSuffix("@irbis.kz") == true
                             ? "@\(displayName.lowercased())"
                             : "Google аккаунт")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    Spacer()
                    Button {
                        supabase.signOut()
                    } label: {
                        Image(systemName: "rectangle.portrait.and.arrow.right")
                            .foregroundColor(.secondary)
                            .frame(width: 36, height: 36)
                            .background(Color.gray.opacity(0.1))
                            .cornerRadius(10)
                    }
                }
                .padding(18)
                .neuCard()
            }

            // Stats row
            HStack(spacing: 0) {
                ProfileStat(value: "\(store.streak)", label: "Серия", icon: "flame.fill", color: .orange)
                Divider().frame(height: 40)
                ProfileStat(value: "\(store.xp)", label: "XP", icon: "bolt.fill", color: .irbisGold)
                Divider().frame(height: 40)
                ProfileStat(value: sub.isPremium ? "∞" : "\(store.hearts)/\(store.maxHearts)",
                            label: "Жизни", icon: "heart.fill", color: .red)
                Divider().frame(height: 40)
                ProfileStat(value: "\(store.accuracy)%", label: "Точность", icon: "percent", color: .irbisSuccess)
            }
            .padding(.vertical, 8)
            .neuCard()
            .padding(.top, 12)
        }
    }

    // ─── Subscription card ────────────────────────────────────────────────

    private var subscriptionCard: some View {
        Group {
            if sub.isPremium {
                HStack(spacing: 14) {
                    Image(systemName: "crown.fill")
                        .font(.system(size: 22))
                        .foregroundColor(.irbisGold)
                    VStack(alignment: .leading, spacing: 3) {
                        Text("Premium активен")
                            .font(.headline.bold())
                            .foregroundColor(.white)
                        Text("Все предметы и функции открыты")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.75))
                    }
                    Spacer()
                    Image(systemName: "checkmark.seal.fill")
                        .foregroundColor(.irbisGold)
                        .font(.title3)
                }
                .padding(18)
                .background(
                    LinearGradient(colors: [.irbisIndigo, Color(red: 0.49, green: 0.28, blue: 0.93)],
                                   startPoint: .leading, endPoint: .trailing)
                )
                .cornerRadius(20)
            } else {
                Button { showPaywall = true } label: {
                    HStack(spacing: 14) {
                        Image(systemName: "crown.fill")
                            .font(.system(size: 20))
                            .foregroundColor(.irbisIndigo)
                        VStack(alignment: .leading, spacing: 3) {
                            Text("Получить Premium")
                                .font(.headline.bold())
                                .foregroundColor(.primary)
                            Text("Все предметы · Безлимит жизней · Без рекламы")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        Spacer()
                        Text("от 2 990 ₸")
                            .font(.caption.bold())
                            .foregroundColor(.irbisIndigo)
                        Image(systemName: "chevron.right")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .padding(18)
                    .background(Color.white)
                    .cornerRadius(20)
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(style: StrokeStyle(lineWidth: 1.5, dash: [6]))
                            .foregroundColor(Color.irbisIndigo.opacity(0.4))
                    )
                }
            }
        }
    }

    // ─── Badges ───────────────────────────────────────────────────────────

    private let badges: [(emoji: String, label: String, earned: (GameStore) -> Bool)] = [
        ("🔥", "Серия 7 дней",   { $0.streak >= 7 }),
        ("🎯", "Точность 80%+",  { $0.accuracy >= 80 }),
        ("💡", "100 вопросов",   { $0.totalAnswered >= 100 }),
        ("⭐", "500 XP",          { $0.xp >= 500 }),
        ("🏆", "Тема пройдена",  { !$0.completedTopics.isEmpty }),
        ("🚀", "Прогноз 100+",   { $0.predictedScore >= 100 }),
    ]

    private var badgesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("🏅 ДОСТИЖЕНИЯ")
                .font(.caption.bold())
                .foregroundColor(.secondary)
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 3), spacing: 10) {
                ForEach(badges, id: \.label) { badge in
                    let earned = badge.earned(store)
                    VStack(spacing: 6) {
                        Text(badge.emoji).font(.system(size: 30))
                        Text(badge.label)
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .neuCard()
                    .opacity(earned ? 1 : 0.35)
                    .grayscale(earned ? 0 : 1)
                }
            }
        }
    }

    // ─── Wrong answers archive ────────────────────────────────────────────

    private var wrongAnswersSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("📕 АРХИВ ОШИБОК (\(store.wrongAnswers.count))")
                .font(.caption.bold())
                .foregroundColor(.secondary)

            if store.wrongAnswers.isEmpty {
                VStack(spacing: 10) {
                    Text("🎉").font(.system(size: 44))
                    Text("Ошибок нет!")
                        .font(.headline.bold())
                    Text("Продолжай учиться")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(30)
                .neuCard()
            } else {
                VStack(spacing: 8) {
                    ForEach(store.wrongAnswers.prefix(15)) { wa in
                        WrongAnswerRow(wa: wa, expandedID: $expandedWA)
                    }
                }
            }
        }
    }

    // ─── Settings ─────────────────────────────────────────────────────────

    private var settingsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("⚙️ НАСТРОЙКИ")
                .font(.caption.bold())
                .foregroundColor(.secondary)

            Button { store.refillHearts() } label: {
                SettingsRow(icon: "heart.fill", iconColor: .red,
                            title: "Восстановить жизни",
                            subtitle: "\(store.hearts)/\(store.maxHearts) жизней")
            }

            Button { showReset = true } label: {
                SettingsRow(icon: "arrow.counterclockwise", iconColor: .orange,
                            title: "Сбросить прогресс",
                            subtitle: "Начать с нуля")
            }
        }
    }
}

// ─── Sub-views ─────────────────────────────────────────────────────────────

private struct ProfileStat: View {
    let value: String; let label: String; let icon: String; let color: Color
    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: icon).foregroundColor(color).font(.system(size: 14))
            Text(value).font(.system(size: 14, weight: .black))
            Text(label).font(.system(size: 9, weight: .bold)).foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
    }
}

private struct WrongAnswerRow: View {
    let wa: WrongAnswer
    @Binding var expandedID: String?
    var isExpanded: Bool { expandedID == wa.id }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button {
                withAnimation(.spring(response: 0.35)) {
                    expandedID = isExpanded ? nil : wa.id
                }
            } label: {
                HStack(alignment: .top, spacing: 10) {
                    Text("❌").font(.system(size: 16))
                    VStack(alignment: .leading, spacing: 4) {
                        Text(wa.questionText)
                            .font(.subheadline.bold())
                            .foregroundColor(.primary)
                            .lineLimit(2)
                            .multilineTextAlignment(.leading)
                        Text("\(wa.subject) · \(wa.topic)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    Spacer()
                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .padding(14)
            }

            if isExpanded {
                VStack(spacing: 8) {
                    // Correct answer
                    HStack(spacing: 8) {
                        Image(systemName: "checkmark.circle.fill").foregroundColor(.irbisSuccess)
                        Text(wa.correctAnswer).font(.subheadline.bold())
                            .foregroundColor(Color(red: 0.13, green: 0.55, blue: 0.31))
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(10)
                    .background(Color.irbisSuccess.opacity(0.08))
                    .cornerRadius(10)

                    // Explanation
                    Text(wa.explanation)
                        .font(.caption)
                        .foregroundColor(.primary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(10)
                        .background(Color.irbisIndigo.opacity(0.06))
                        .cornerRadius(10)
                }
                .padding(.horizontal, 14)
                .padding(.bottom, 14)
            }
        }
        .background(Color.white)
        .cornerRadius(16)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.gray.opacity(0.1), lineWidth: 1)
        )
    }
}

private struct SettingsRow: View {
    let icon: String; let iconColor: Color
    let title: String; let subtitle: String

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .foregroundColor(iconColor)
                .frame(width: 36, height: 36)
                .background(iconColor.opacity(0.12))
                .cornerRadius(10)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.subheadline.bold()).foregroundColor(.primary)
                Text(subtitle).font(.caption).foregroundColor(.secondary)
            }
            Spacer()
            Image(systemName: "chevron.right").font(.caption).foregroundColor(.secondary)
        }
        .padding(14)
        .neuCard()
    }
}
