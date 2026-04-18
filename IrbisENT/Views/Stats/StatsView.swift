// IrbisENT/Views/Stats/StatsView.swift

import SwiftUI
import Charts

struct StatsView: View {
    @EnvironmentObject var store: GameStore
    @EnvironmentObject var sub: SubscriptionService

    let weeklyData: [(day: String, correct: Int, total: Int)] = [
        ("Пн", 8, 10), ("Вт", 12, 15), ("Ср", 6, 12),
        ("Чт", 15, 18), ("Пт", 20, 22), ("Сб", 4, 8), ("Вс", 10, 11)
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {

                    // Level card
                    LevelCardView()
                        .padding(.horizontal)

                    // Metrics
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())],
                              spacing: 12) {
                        MetricCard(label: "ТОЧНОСТЬ",  value: "\(store.accuracy)%",
                                   icon: "target",    color: .irbisSuccess)
                        MetricCard(label: "ОПЫТ",      value: "\(store.xp)",
                                   icon: "bolt.fill",  color: .irbisGold)
                        MetricCard(label: "ОТВЕТОВ",   value: "\(store.totalAnswered)",
                                   icon: "bubble.left.fill", color: .irbisIndigo)
                        MetricCard(label: "ПРОГНОЗ",   value: "\(store.predictedScore)",
                                   icon: "chart.line.uptrend.xyaxis", color: .orange)
                    }
                    .padding(.horizontal)

                    // Weekly chart (iOS 16+)
                    if #available(iOS 16, *) {
                        WeeklyChartView(data: weeklyData)
                            .padding(.horizontal)
                    }

                    // Grant calculator
                    GrantCalculatorView()
                        .padding(.horizontal)

                    if !sub.isPremium { Color.clear.frame(height: 50) }
                }
                .padding(.vertical)
            }
            .background(Color.irbisBg.ignoresSafeArea())
            .navigationTitle("Аналитика 📊")
        }
        .withAdBanner()
    }
}

private struct LevelCardView: View {
    @EnvironmentObject var store: GameStore

    var body: some View {
        let level     = store.currentLevel
        let nextLevel = XPLevel.all.first { $0.minXP > store.xp } ?? level
        let pct       = Double(store.xp - level.minXP) / Double(nextLevel.minXP - level.minXP)

        ZStack {
            LinearGradient(colors: [.irbisIndigo, Color(red: 0.49, green: 0.28, blue: 0.93)],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
                .cornerRadius(20)

            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text(level.emoji).font(.system(size: 36))
                    VStack(alignment: .leading, spacing: 2) {
                        Text("УРОВЕНЬ \(level.level)")
                            .font(.system(size: 10, weight: .black))
                            .foregroundColor(.white.opacity(0.6))
                        Text(level.label)
                            .font(.title3.bold())
                            .foregroundColor(.white)
                    }
                    Spacer()
                    Text("\(store.xp) XP")
                        .font(.caption.bold())
                        .foregroundColor(.white.opacity(0.8))
                }
                ProgressView(value: pct)
                    .tint(.irbisGold)
                    .background(Color.white.opacity(0.2))
                    .cornerRadius(4)
                HStack {
                    Text("\(store.xp) XP")
                    Spacer()
                    Text("До «\(nextLevel.label)»: \(max(0, nextLevel.minXP - store.xp)) XP")
                }
                .font(.caption)
                .foregroundColor(.white.opacity(0.6))
            }
            .padding(20)
        }
        .frame(height: 120)
    }
}

private struct MetricCard: View {
    let label: String
    let value: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 18))
                .foregroundColor(color)
                .frame(width: 40, height: 40)
                .background(color.opacity(0.12))
                .cornerRadius(12)
            Text(label)
                .font(.system(size: 9, weight: .black))
                .foregroundColor(.secondary)
            Text(value)
                .font(.system(size: 22, weight: .black, design: .rounded))
                .foregroundColor(color)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .neuCard()
    }
}

@available(iOS 16, *)
private struct WeeklyChartView: View {
    let data: [(day: String, correct: Int, total: Int)]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Активность недели")
                .font(.headline.bold())
            Chart {
                ForEach(data, id: \.day) { d in
                    BarMark(x: .value("День", d.day),
                            y: .value("Всего", d.total))
                        .foregroundStyle(Color.irbisIndigo.opacity(0.2))
                    BarMark(x: .value("День", d.day),
                            y: .value("Верных", d.correct))
                        .foregroundStyle(Color.irbisIndigo)
                }
            }
            .frame(height: 140)
            .chartYAxis(.hidden)
        }
        .padding(16)
        .neuCard()
    }
}

private struct GrantCalculatorView: View {
    @EnvironmentObject var store: GameStore
    @State private var isExpanded = false

    let grants: [(name: String, score: Int, emoji: String)] = [
        ("Назарбаев Университет", 130, "🏛️"),
        ("КазНУ им. аль-Фараби",  110, "⚖️"),
        ("КазНТУ им. Сатпаева",   105, "⛏️"),
        ("ЕНУ им. Гумилёва",      100, "📚"),
        ("КарУ им. Букетова",      90, "📊"),
        ("Региональные вузы",      65, "🎓"),
    ]

    var eligible: [(name: String, score: Int, emoji: String)] {
        grants.filter { store.predictedScore >= $0.score }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Button {
                withAnimation(.spring()) { isExpanded.toggle() }
            } label: {
                HStack {
                    Label("Калькулятор грантов 2025",
                          systemImage: "graduationcap.fill")
                        .font(.headline.bold())
                        .foregroundColor(.primary)
                    Spacer()
                    Text("\(eligible.count) вузов")
                        .font(.caption.bold())
                        .foregroundColor(.irbisIndigo)
                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .foregroundColor(.secondary)
                        .font(.caption)
                }
            }

            if isExpanded {
                VStack(spacing: 8) {
                    ForEach(grants, id: \.name) { g in
                        let ok = store.predictedScore >= g.score
                        HStack {
                            Text(g.emoji).font(.system(size: 20))
                            Text(g.name).font(.subheadline).foregroundColor(ok ? .primary : .secondary)
                            Spacer()
                            if ok {
                                Label("от \(g.score)", systemImage: "checkmark.circle.fill")
                                    .font(.caption.bold())
                                    .foregroundColor(.irbisSuccess)
                            } else {
                                Text("+\(g.score - store.predictedScore) ещё")
                                    .font(.caption.bold())
                                    .foregroundColor(.orange)
                            }
                        }
                        .padding(10)
                        .background(ok ? Color.irbisSuccess.opacity(0.06) : Color.gray.opacity(0.04))
                        .cornerRadius(12)
                    }
                }
            }
        }
        .padding(16)
        .neuCard()
    }
}

#Preview {
    StatsView()
        .environmentObject(GameStore.shared)
        .environmentObject(SubscriptionService.shared)
}
