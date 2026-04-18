// IrbisENT/Views/Home/HomeView.swift

import SwiftUI

struct HomeView: View {
    @EnvironmentObject var store:    GameStore
    @EnvironmentObject var questions: QuestionsService
    @EnvironmentObject var sub:      SubscriptionService
    @EnvironmentObject var supabase: SupabaseService

    @State private var showAuth    = false
    @State private var showPaywall = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {

                    // ── Mascot greeting ───────────────────────────────────
                    HStack {
                        MascotView(state: mascotState, customMessage: mascotMessage)
                        Spacer()
                    }
                    .padding(.horizontal)

                    // ── Score card ────────────────────────────────────────
                    ScoreCardView()
                        .padding(.horizontal)

                    // ── Stats row ─────────────────────────────────────────
                    HStack(spacing: 12) {
                        StatPill(icon: "flame.fill",   value: "\(store.streak)д",
                                 label: "Серия",   color: .orange)
                        StatPill(icon: "bolt.fill",    value: "\(store.xp)",
                                 label: "XP",      color: .irbisGold)
                        StatPill(icon: "heart.fill",   value: sub.isPremium ? "∞" : "\(store.hearts)/\(store.maxHearts)",
                                 label: "Жизни",   color: .red)
                        StatPill(icon: "percent",      value: "\(store.accuracy)%",
                                 label: "Точность", color: .irbisSuccess)
                    }
                    .padding(.horizontal)

                    // ── Quick actions ─────────────────────────────────────
                    VStack(alignment: .leading, spacing: 12) {
                        Text("⚡ БЫСТРЫЙ СТАРТ")
                            .font(.caption.bold())
                            .foregroundColor(.secondary)
                            .padding(.horizontal)

                        HStack(spacing: 12) {
                            NavigationLink(destination: MapView()) {
                                QuickActionCard(
                                    icon: "book.fill",
                                    title: "Учиться",
                                    subtitle: "Выбрать предмет",
                                    gradient: [.irbisIndigo, Color(red: 0.49, green: 0.28, blue: 0.93)]
                                )
                            }

                            NavigationLink(destination: SimulatorView()) {
                                QuickActionCard(
                                    icon: sub.isPremium ? "timer" : "lock.fill",
                                    title: "Симулятор",
                                    subtitle: sub.isPremium ? "Полный ЕНТ" : "Premium",
                                    gradient: sub.isPremium
                                        ? [.orange, .yellow]
                                        : [Color.gray.opacity(0.6), Color.gray.opacity(0.4)]
                                )
                            }
                        }
                        .padding(.horizontal)
                    }

                    // ── Subjects grid ─────────────────────────────────────
                    VStack(alignment: .leading, spacing: 12) {
                        Text("📚 ПРЕДМЕТЫ")
                            .font(.caption.bold())
                            .foregroundColor(.secondary)
                            .padding(.horizontal)

                        if questions.isLoading {
                            HStack {
                                ProgressView()
                                Text("Загружаем вопросы…").font(.caption).foregroundColor(.secondary)
                            }
                            .padding(.horizontal)
                        } else {
                            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())],
                                      spacing: 12) {
                                ForEach(questions.subjects) { subject in
                                    SubjectCard(subject: subject, showPaywall: $showPaywall)
                                }
                            }
                            .padding(.horizontal)
                        }
                    }

                    // ── Auth prompt ───────────────────────────────────────
                    if supabase.currentUser == nil {
                        Button {
                            showAuth = true
                        } label: {
                            HStack {
                                Image(systemName: "person.crop.circle.badge.plus")
                                Text("Войти для синхронизации прогресса")
                                    .font(.subheadline.bold())
                                Spacer()
                                Image(systemName: "chevron.right")
                            }
                            .padding()
                            .background(Color.irbisIndigo.opacity(0.08))
                            .foregroundColor(.irbisIndigo)
                            .cornerRadius(16)
                            .padding(.horizontal)
                        }
                    }

                    // Bottom ad banner for free users
                    if !sub.isPremium { Color.clear.frame(height: 50) }
                }
                .padding(.vertical)
            }
            .background(Color.irbisBg.ignoresSafeArea())
            .navigationTitle("Ирбис ЕНТ 🐆")
            .navigationBarTitleDisplayMode(.large)
        }
        .withAdBanner()
        .sheet(isPresented: $showAuth) { AuthView() }
        .sheet(isPresented: $showPaywall) {
            PaywallView(reason: "Откройте все предметы")
        }
    }

    private var mascotState: MascotState {
        if store.streak >= 7 { return .proud }
        return .encouraging
    }

    private var mascotMessage: String {
        if store.streak >= 7 { return "\(store.streak) дней подряд! Ты машина! 🚀" }
        if store.xp > 500    { return "Отличный прогресс! Продолжай! 💪" }
        return "Привет! Готов учиться сегодня? 📚"
    }
}

// ─── Sub-views ─────────────────────────────────────────────────────────────

struct StatPill: View {
    let icon: String
    let value: String
    let label: String
    let color: Color

    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .foregroundColor(color)
                .font(.system(size: 16))
            Text(value)
                .font(.system(size: 14, weight: .black))
            Text(label)
                .font(.system(size: 9, weight: .bold))
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .neuCard()
    }
}

struct QuickActionCard: View {
    let icon: String
    let title: String
    let subtitle: String
    let gradient: [Color]

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 22))
                .foregroundColor(.white)
                .frame(width: 42, height: 42)
                .background(Color.white.opacity(0.25))
                .cornerRadius(12)

            Text(title)
                .font(.headline.bold())
                .foregroundColor(.white)
            Text(subtitle)
                .font(.caption)
                .foregroundColor(.white.opacity(0.8))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(
            LinearGradient(colors: gradient, startPoint: .topLeading, endPoint: .bottomTrailing)
        )
        .cornerRadius(20)
        .shadow(color: gradient.first?.opacity(0.3) ?? .clear, radius: 8, y: 4)
    }
}

struct SubjectCard: View {
    let subject: SubjectItem
    @Binding var showPaywall: Bool
    @EnvironmentObject var store: GameStore
    @EnvironmentObject var sub: SubscriptionService

    var completed: Int {
        subject.topics.filter { store.completedTopics.contains($0.id) }.count
    }
    var progress: Double {
        guard subject.topics.count > 0 else { return 0 }
        return Double(completed) / Double(subject.topics.count)
    }
    var locked: Bool { subject.isPremium && !sub.isPremium }

    var body: some View {
        Group {
            if locked {
                Button { showPaywall = true } label: { cardContent }
            } else {
                NavigationLink(destination: TopicListView(subject: subject)) {
                    cardContent
                }
            }
        }
    }

    private var cardContent: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(subjectEmoji(for: subject.id))
                    .font(.system(size: 28))
                Spacer()
                if locked {
                    Image(systemName: "lock.fill")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            Text(subject.name)
                .font(.system(size: 13, weight: .black))
                .foregroundColor(locked ? .secondary : .primary)
                .lineLimit(2)
                .minimumScaleFactor(0.8)

            // Progress bar
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.gray.opacity(0.15))
                    RoundedRectangle(cornerRadius: 4)
                        .fill(subjectGradient(for: subject.id))
                        .frame(width: geo.size.width * progress)
                }
                .frame(height: 5)
            }
            .frame(height: 5)

            Text("\(completed)/\(subject.topics.count) тем")
                .font(.caption2.bold())
                .foregroundColor(.secondary)
        }
        .padding(14)
        .neuCard()
        .opacity(locked ? 0.7 : 1)
    }
}

// ─── Score card ─────────────────────────────────────────────────────────────

struct ScoreCardView: View {
    @EnvironmentObject var store: GameStore

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [.irbisIndigo, Color(red: 0.49, green: 0.28, blue: 0.93)],
                startPoint: .topLeading, endPoint: .bottomTrailing
            )
            .cornerRadius(24)

            HStack {
                VStack(alignment: .leading, spacing: 6) {
                    Text("📊 ПРОГНОЗ ЕНТ")
                        .font(.system(size: 11, weight: .black))
                        .foregroundColor(.white.opacity(0.7))
                    HStack(alignment: .bottom, spacing: 4) {
                        Text("\(store.predictedScore)")
                            .font(.system(size: 52, weight: .black, design: .rounded))
                            .foregroundColor(.white)
                        Text("/140")
                            .font(.title3)
                            .foregroundColor(.white.opacity(0.6))
                            .padding(.bottom, 8)
                    }
                    Text(scoreLabel)
                        .font(.caption.bold())
                        .foregroundColor(.white.opacity(0.85))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(Color.white.opacity(0.2))
                        .cornerRadius(20)
                }
                Spacer()
                // Ring
                ZStack {
                    Circle()
                        .stroke(Color.white.opacity(0.2), lineWidth: 8)
                    Circle()
                        .trim(from: 0, to: CGFloat(store.predictedScore) / 140)
                        .stroke(Color.irbisGold, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                    Text("\(Int(Double(store.predictedScore) / 1.4))%")
                        .font(.system(size: 14, weight: .black))
                        .foregroundColor(.white)
                }
                .frame(width: 80, height: 80)
            }
            .padding(20)
        }
        .frame(height: 130)
    }

    private var scoreLabel: String {
        switch store.predictedScore {
        case 110...: return "Отлично!"
        case 90...:  return "Хорошо"
        case 70...:  return "Неплохо"
        default:     return "Работаем!"
        }
    }
}

#Preview {
    HomeView()
        .environmentObject(GameStore.shared)
        .environmentObject(QuestionsService.shared)
        .environmentObject(SubscriptionService.shared)
        .environmentObject(SupabaseService.shared)
}
