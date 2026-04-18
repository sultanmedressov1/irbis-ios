// IrbisENT/Views/Simulator/SimulatorView.swift

import SwiftUI

struct SimulatorView: View {
    @EnvironmentObject var questions: QuestionsService
    @EnvironmentObject var sub: SubscriptionService
    @State private var simState: SimState = .intro
    @State private var showPaywall = false

    enum SimState { case intro, running, finished }

    var body: some View {
        NavigationStack {
            Group {
                switch simState {
                case .intro:    introView
                case .running:  SimulatorRunView(onFinish: { simState = .finished })
                case .finished: SimulatorResultsView(onRetry: { simState = .intro })
                }
            }
            .navigationTitle(simState == .intro ? "Симулятор ЕНТ" : "")
            .navigationBarTitleDisplayMode(.large)
            .background(Color.irbisBg.ignoresSafeArea())
        }
        .sheet(isPresented: $showPaywall) {
            PaywallView(reason: "Симулятор ЕНТ — только Premium")
        }
    }

    private var introView: some View {
        ScrollView {
            VStack(spacing: 28) {

                // Hero icon
                ZStack {
                    RoundedRectangle(cornerRadius: 28)
                        .fill(
                            LinearGradient(colors: [.orange, .yellow],
                                           startPoint: .topLeading, endPoint: .bottomTrailing)
                        )
                        .frame(width: 100, height: 100)
                        .shadow(color: .orange.opacity(0.4), radius: 16, y: 8)
                    Text("⏱️").font(.system(size: 52))
                }
                .padding(.top, 20)

                VStack(spacing: 8) {
                    Text("Симулятор ЕНТ")
                        .font(.custom("Helvetica Neue", size: 28).bold())
                    Text("20 вопросов · 20 минут · Реальный формат")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    if !sub.isPremium {
                        Label("Только для Premium", systemImage: "lock.fill")
                            .font(.caption.bold())
                            .foregroundColor(.irbisIndigo)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 6)
                            .background(Color.irbisIndigo.opacity(0.1))
                            .cornerRadius(20)
                    }
                }
                .multilineTextAlignment(.center)

                MascotView(
                    state: sub.isPremium ? .encouraging : .idle,
                    customMessage: sub.isPremium
                        ? "Представь что это настоящий ЕНТ! 🎯"
                        : "Подпишись на Premium — открой симулятор! 🚀"
                )
                .padding(.horizontal)

                // Info cards
                VStack(spacing: 10) {
                    ForEach([
                        ("📋", "20 вопросов из всех предметов"),
                        ("⏱️", "20 минут на выполнение"),
                        ("🎯", "Результат в баллах ЕНТ"),
                        (sub.isPremium ? "❤️" : "🔒",
                         sub.isPremium ? "Жизни не теряются" : "Требуется Premium"),
                    ], id: \.1) { emoji, text in
                        HStack(spacing: 12) {
                            Text(emoji).font(.system(size: 22))
                            Text(text).font(.subheadline.bold())
                            Spacer()
                        }
                        .padding(14)
                        .background(Color.white)
                        .cornerRadius(14)
                    }
                }
                .padding(.horizontal)

                // CTA
                Button {
                    if sub.isPremium { simState = .running }
                    else { showPaywall = true }
                } label: {
                    Text(sub.isPremium ? "Начать симуляцию! 🚀" : "Открыть Premium ✨")
                        .font(.headline.bold())
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(
                            sub.isPremium
                                ? LinearGradient(colors: [.orange, .yellow],
                                                 startPoint: .leading, endPoint: .trailing)
                                : LinearGradient(colors: [.irbisIndigo, Color(red: 0.49, green: 0.28, blue: 0.93)],
                                                 startPoint: .leading, endPoint: .trailing)
                        )
                        .foregroundColor(.white)
                        .cornerRadius(18)
                        .shadow(color: (sub.isPremium ? Color.orange : .irbisIndigo).opacity(0.35),
                                radius: 10, y: 5)
                }
                .padding(.horizontal)
                .padding(.bottom, 40)
            }
        }
    }
}

// ─── Running state ─────────────────────────────────────────────────────────

struct SimulatorRunView: View {
    let onFinish: () -> Void
    @EnvironmentObject var questions: QuestionsService

    @State private var simQuestions: [SimQuestion] = []
    @State private var answers:      [Int?] = []
    @State private var current = 0
    @State private var selected: Int? = nil
    @State private var confirmed = false
    @State private var timeLeft  = 20 * 60
    @State private var timer: Timer?

    struct SimQuestion: Identifiable {
        let id = UUID()
        let question: QuestionItem
        let subjectName: String
    }

    let labels = ["А", "Б", "В", "Г"]

    var progress: Double {
        guard !simQuestions.isEmpty else { return 0 }
        return Double(current) / Double(simQuestions.count)
    }
    var mm: String { String(format: "%02d", timeLeft / 60) }
    var ss: String { String(format: "%02d", timeLeft % 60) }
    var warn: Bool { timeLeft < 120 }

    var body: some View {
        VStack(spacing: 0) {
            // Top bar
            HStack {
                Button("Завершить", role: .destructive) { finishSim() }
                    .font(.subheadline)
                Spacer()
                // Timer
                HStack(spacing: 4) {
                    Image(systemName: "clock.fill")
                    Text("\(mm):\(ss)")
                        .font(.headline.bold())
                        .monospacedDigit()
                }
                .padding(.horizontal, 14).padding(.vertical, 7)
                .background(warn ? Color.red.opacity(0.12) : Color.irbisIndigo.opacity(0.1))
                .foregroundColor(warn ? .red : .irbisIndigo)
                .cornerRadius(20)
                .animation(.easeInOut, value: warn)
                Spacer()
                Text("\(current + 1)/\(simQuestions.count)")
                    .font(.caption.bold()).foregroundColor(.secondary)
            }
            .padding()

            // Progress
            ProgressView(value: progress)
                .tint(.orange).padding(.horizontal)

            if current < simQuestions.count {
                let sq = simQuestions[current]
                ScrollView {
                    VStack(spacing: 16) {
                        // Question
                        VStack(alignment: .leading, spacing: 10) {
                            Text(sq.subjectName.uppercased())
                                .font(.system(size: 10, weight: .black))
                                .foregroundColor(.orange)
                            Text(sq.question.text)
                                .font(.body.bold())
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(18).neuCard().padding(.horizontal)

                        // Options
                        VStack(spacing: 10) {
                            ForEach(0..<sq.question.options.count, id: \.self) { i in
                                optionBtn(i, question: sq.question)
                            }
                        }
                        .padding(.horizontal)

                        // Confirm
                        Button {
                            guard !confirmed, let sel = selected else { return }
                            var a = answers; a[current] = sel; answers = a
                            confirmed = true
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
                                if current + 1 >= simQuestions.count { finishSim() }
                                else { current += 1; selected = nil; confirmed = false }
                            }
                        } label: {
                            Text(confirmed ? "Следующий…" : "Подтвердить ответ")
                                .font(.headline.bold())
                                .frame(maxWidth: .infinity).frame(height: 52)
                                .background(selected != nil && !confirmed
                                    ? Color.orange : Color.gray.opacity(0.15))
                                .foregroundColor(selected != nil && !confirmed ? .white : .secondary)
                                .cornerRadius(16)
                        }
                        .disabled(selected == nil || confirmed)
                        .padding(.horizontal)
                        .padding(.bottom, 30)
                    }
                    .padding(.top, 16)
                }
            }
        }
        .background(Color.irbisBg.ignoresSafeArea())
        .onAppear { setup() }
        .onDisappear { timer?.invalidate() }
        .navigationBarBackButtonHidden()
        .navigationTitle("").navigationBarHidden(true)
    }

    private func optionBtn(_ i: Int, question: QuestionItem) -> some View {
        let isSel = selected == i
        let isCor = i == question.correct
        var (bg, border, labelBg): (Color, Color, Color)
        if !confirmed {
            (bg, border, labelBg) = isSel
                ? (.irbisIndigo.opacity(0.08), .irbisIndigo, .irbisIndigo)
                : (.white, .gray.opacity(0.2), .gray.opacity(0.15))
        } else {
            if isSel && isCor   { (bg, border, labelBg) = (.green.opacity(0.08),   .irbisSuccess, .irbisSuccess) }
            else if isSel       { (bg, border, labelBg) = (.red.opacity(0.08),     .red,   .red) }
            else if isCor       { (bg, border, labelBg) = (.green.opacity(0.06),   .irbisSuccess.opacity(0.5), .irbisSuccess) }
            else                { (bg, border, labelBg) = (.white.opacity(0.5),    .gray.opacity(0.1), .gray.opacity(0.1)) }
        }

        return Button { if !confirmed { selected = i } } label: {
            HStack(spacing: 12) {
                Text(labels[i]).font(.system(size: 13, weight: .black))
                    .frame(width: 32, height: 32)
                    .background(labelBg).foregroundColor(isSel || (confirmed && isCor) ? .white : .primary)
                    .cornerRadius(10)
                Text(question.options[i]).font(.subheadline.bold())
                    .foregroundColor(confirmed && !isSel && !isCor ? .secondary : .primary)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(14)
            .background(bg).cornerRadius(14)
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(border.opacity(0.6), lineWidth: 1.5))
        }
        .disabled(confirmed)
    }

    private func setup() {
        // Shuffle all questions and take 20
        let all = questions.subjects.flatMap { s in
            s.topics.flatMap { t in
                t.questions.map { SimQuestion(question: $0, subjectName: s.name) }
            }
        }
        simQuestions = Array(all.shuffled().prefix(20))
        answers = Array(repeating: nil, count: simQuestions.count)

        // Start timer
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            if timeLeft > 0 { timeLeft -= 1 }
            else { finishSim() }
        }
    }

    private func finishSim() {
        timer?.invalidate()
        // Store results in UserDefaults for results screen
        let correct = answers.enumerated().filter { $0.element == simQuestions[$0.offset].question.correct }.count
        UserDefaults.standard.set(correct, forKey: "sim_correct")
        UserDefaults.standard.set(simQuestions.count, forKey: "sim_total")
        onFinish()
    }
}

// ─── Results ───────────────────────────────────────────────────────────────

struct SimulatorResultsView: View {
    let onRetry: () -> Void
    @Environment(\.dismiss) var dismiss

    var correct: Int { UserDefaults.standard.integer(forKey: "sim_correct") }
    var total:   Int { UserDefaults.standard.integer(forKey: "sim_total") }
    var pct:     Int { total > 0 ? Int(Double(correct) / Double(total) * 100) : 0 }
    var score:   Int { 50 + correct * 5 }

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                Spacer(minLength: 20)

                Text("🏆").font(.system(size: 80))

                MascotView(
                    state: pct >= 70 ? .proud : .encouraging,
                    customMessage: pct >= 80 ? "Отлично! Ты готов к ЕНТ!" :
                                   pct >= 60 ? "Хорошо! Ещё немного!" :
                                               "Не сдавайся! Повтори темы!"
                )

                Text("Результаты")
                    .font(.custom("Helvetica Neue", size: 28).bold())

                // Results grid
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                    ResultTile(value: "\(score)", label: "Баллов ЕНТ", color: .irbisIndigo)
                    ResultTile(value: "\(pct)%",  label: "Точность",   color: .irbisSuccess)
                    ResultTile(value: "\(correct)", label: "Верно",    color: .orange)
                    ResultTile(value: "\(total - correct)", label: "Ошибок", color: .red)
                }
                .padding(.horizontal)

                // Buttons
                VStack(spacing: 12) {
                    Button(action: onRetry) {
                        Label("Попробовать снова", systemImage: "arrow.counterclockwise")
                            .font(.headline.bold())
                            .frame(maxWidth: .infinity).frame(height: 52)
                            .background(Color.irbisIndigo)
                            .foregroundColor(.white).cornerRadius(16)
                    }
                    Button("На главную") { dismiss() }
                        .font(.subheadline.bold()).foregroundColor(.secondary)
                }
                .padding(.horizontal)
                .padding(.bottom, 40)
            }
        }
        .background(Color.irbisBg.ignoresSafeArea())
        .navigationBarBackButtonHidden()
        .navigationTitle("").navigationBarHidden(true)
    }
}

private struct ResultTile: View {
    let value: String; let label: String; let color: Color
    var body: some View {
        VStack(spacing: 6) {
            Text(value).font(.system(size: 28, weight: .black, design: .rounded)).foregroundColor(color)
            Text(label).font(.caption.bold()).foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity).padding(.vertical, 20)
        .background(color.opacity(0.08)).cornerRadius(16)
    }
}
