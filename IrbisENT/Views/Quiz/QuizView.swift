// IrbisENT/Views/Quiz/QuizView.swift

import SwiftUI

struct QuizView: View {
    let subject: SubjectItem
    let topic: TopicItem

    @EnvironmentObject var store: GameStore
    @EnvironmentObject var sub: SubscriptionService
    @Environment(\.dismiss) var dismiss

    @State private var currentIndex = 0
    @State private var selected: Int? = nil
    @State private var answerState: AnswerState = .idle
    @State private var score = 0
    @State private var xpGained = 0
    @State private var localHearts: Int
    @State private var finished = false
    @State private var showKnowledge = false
    @State private var showAd = false

    enum AnswerState { case idle, correct, wrong }

    let labels = ["А", "Б", "В", "Г"]

    init(subject: SubjectItem, topic: TopicItem) {
        self.subject = subject
        self.topic = topic
        self._localHearts = State(initialValue: GameStore.shared.hearts)
    }

    var question: QuestionItem? {
        guard currentIndex < topic.questions.count else { return nil }
        return topic.questions[currentIndex]
    }

    var progress: Double {
        guard !topic.questions.isEmpty else { return 0 }
        return Double(currentIndex) / Double(topic.questions.count)
    }

    var body: some View {
        ZStack {
            Color.irbisBg.ignoresSafeArea()

            if finished {
                FinishedView(
                    score: score,
                    total: topic.questions.count,
                    xpGained: xpGained,
                    topicTitle: topic.title,
                    dismiss: { dismiss() },
                    retry: { resetQuiz() }
                )
            } else if let q = question {
                VStack(spacing: 0) {
                    quizHeader
                    ScrollView {
                        VStack(spacing: 16) {
                            MascotView(state: mascotState)
                                .padding(.horizontal)
                                .padding(.top)
                            questionCard(q)
                            optionsGrid(q)
                                .padding(.horizontal)
                            Spacer(minLength: 60)
                        }
                    }
                }
            }

            // Knowledge card overlay
            if showKnowledge, let q = question {
                KnowledgeCardView(
                    question: q,
                    isShowing: $showKnowledge,
                    onDismiss: { advance() }
                )
                .transition(.move(edge: .bottom))
                .zIndex(10)
            }

            // Ad overlay after test
            if showAd {
                AdInterstitialView(isShowing: $showAd, onDismiss: { finished = true })
                    .zIndex(20)
            }
        }
        .navigationBarBackButtonHidden(finished)
        .navigationTitle(topic.title)
        .navigationBarTitleDisplayMode(.inline)
    }

    // ─── Header (progress + hearts + xp) ─────────────────────────────────

    private var quizHeader: some View {
        VStack(spacing: 10) {
            HStack(spacing: 12) {
                // Hearts
                HStack(spacing: 3) {
                    if sub.isPremium {
                        Image(systemName: "heart.fill").foregroundColor(.red)
                        Text("∞").font(.caption.bold()).foregroundColor(.red)
                    } else {
                        ForEach(0..<store.maxHearts, id: \.self) { i in
                            Image(systemName: i < localHearts ? "heart.fill" : "heart")
                                .foregroundColor(i < localHearts ? .red : .gray.opacity(0.3))
                                .font(.system(size: 14))
                        }
                    }
                }
                Spacer()
                // XP gained
                Label("+\(xpGained) XP", systemImage: "bolt.fill")
                    .font(.caption.bold())
                    .foregroundColor(.irbisGold)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Color.irbisGold.opacity(0.12))
                    .cornerRadius(10)
                // Counter
                Text("\(currentIndex + 1)/\(topic.questions.count)")
                    .font(.caption.bold())
                    .foregroundColor(.secondary)
            }
            // Progress bar
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.gray.opacity(0.15))
                    RoundedRectangle(cornerRadius: 4)
                        .fill(subjectGradient(for: subject.id))
                        .frame(width: geo.size.width * progress)
                        .animation(.easeInOut(duration: 0.4), value: progress)
                }
                .frame(height: 6)
            }
            .frame(height: 6)
        }
        .padding(.horizontal)
        .padding(.top, 8)
        .padding(.bottom, 12)
        .background(Color.white.shadow(color: .black.opacity(0.04), radius: 4, y: 2))
    }

    // ─── Question card ─────────────────────────────────────────────────────

    private func questionCard(_ q: QuestionItem) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(subject.name.uppercased())
                .font(.system(size: 10, weight: .black))
                .foregroundColor(.irbisIndigo)
            Text(q.text)
                .font(.body.bold())
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .neuCard()
        .padding(.horizontal)
        .id(currentIndex) // triggers animation on change
        .transition(.asymmetric(
            insertion: .move(edge: .trailing).combined(with: .opacity),
            removal:   .move(edge: .leading).combined(with: .opacity)
        ))
    }

    // ─── Options ──────────────────────────────────────────────────────────

    private func optionsGrid(_ q: QuestionItem) -> some View {
        VStack(spacing: 10) {
            ForEach(0..<q.options.count, id: \.self) { i in
                optionButton(index: i, option: q.options[i], question: q)
            }
        }
    }

    private func optionButton(index: Int, option: String, question: QuestionItem) -> some View {
        let isSel     = selected == index
        let isCorrect = index == question.correct
        let idle      = answerState == .idle

        let (bg, border, textColor, labelBg): (Color, Color, Color, Color) = {
            if idle {
                return isSel
                    ? (.irbisIndigo.opacity(0.1), .irbisIndigo, .irbisIndigo, .irbisIndigo)
                    : (.white, .gray.opacity(0.2), .primary, .gray.opacity(0.15))
            }
            if isSel && answerState == .correct {
                return (.green.opacity(0.08), .green, .green, .green)
            }
            if isSel && answerState == .wrong {
                return (.red.opacity(0.08), .red, .red, .red)
            }
            if !isSel && answerState == .wrong && isCorrect {
                return (.green.opacity(0.08), .green, .green, .green)
            }
            return (.white.opacity(0.5), .gray.opacity(0.1), .secondary, .gray.opacity(0.1))
        }()

        return Button {
            guard answerState == .idle else { return }
            handleAnswer(index: index, question: question)
        } label: {
            HStack(spacing: 12) {
                Text(labels[index])
                    .font(.system(size: 14, weight: .black))
                    .frame(width: 32, height: 32)
                    .background(labelBg)
                    .foregroundColor(isSel || (!idle && isCorrect) ? .white : textColor)
                    .cornerRadius(10)
                    .overlay(
                        RoundedRectangle(cornerRadius: 10).stroke(border.opacity(0.5), lineWidth: 1)
                    )
                Text(option)
                    .font(.subheadline.bold())
                    .foregroundColor(textColor)
                    .frame(maxWidth: .infinity, alignment: .leading)
                if !idle {
                    if isSel && answerState == .correct {
                        Image(systemName: "checkmark.circle.fill").foregroundColor(.green)
                    } else if isSel && answerState == .wrong {
                        Image(systemName: "xmark.circle.fill").foregroundColor(.red)
                    } else if !isSel && isCorrect {
                        Image(systemName: "checkmark.circle.fill").foregroundColor(.green)
                    }
                }
            }
            .padding(14)
            .background(bg)
            .cornerRadius(14)
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(border.opacity(0.5), lineWidth: 1.5))
        }
        .disabled(answerState != .idle)
    }

    // ─── Logic ────────────────────────────────────────────────────────────

    private func handleAnswer(index: Int, question: QuestionItem) {
        selected = index
        let correct = index == question.correct
        answerState = correct ? .correct : .wrong

        if correct {
            store.recordCorrect()
            score    += 1
            xpGained += 10
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.9) { advance() }
        } else {
            store.recordWrong(
                question:    question,
                subjectName: subject.name,
                topicName:   topic.title
            )
            if !sub.isPremium { localHearts = max(0, localHearts - 1) }
            withAnimation(.spring()) { showKnowledge = true }
        }
    }

    private func advance() {
        showKnowledge = false
        if !sub.isPremium && localHearts <= 0 {
            dismiss(); return
        }
        let next = currentIndex + 1
        if next >= topic.questions.count {
            store.completeTopic(topic.id, xpReward: topic.xpReward)
            if sub.isPremium {
                finished = true
            } else {
                showAd = true // show ad before results
            }
        } else {
            withAnimation(.easeInOut(duration: 0.25)) {
                currentIndex = next
                selected = nil
                answerState = .idle
            }
        }
    }

    private func resetQuiz() {
        currentIndex = 0
        selected     = nil
        answerState  = .idle
        score        = 0
        xpGained     = 0
        localHearts  = store.hearts
        finished     = false
        showAd       = false
    }

    private var mascotState: MascotState {
        switch answerState {
        case .correct: return .proud
        case .wrong:   return .sad
        case .idle:    return .thinking
        }
    }
}

// ─── Finished screen ───────────────────────────────────────────────────────

struct FinishedView: View {
    let score: Int
    let total: Int
    let xpGained: Int
    let topicTitle: String
    let dismiss: () -> Void
    let retry: () -> Void

    var accuracy: Int { total > 0 ? Int(Double(score) / Double(total) * 100) : 0 }

    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            // Trophy
            Text("🏆")
                .font(.system(size: 80))
                .scaleEffect(1.0)
                .animation(.spring(response: 0.5, dampingFraction: 0.6), value: true)

            MascotView(state: accuracy >= 70 ? .proud : .encouraging)

            Text("Тема пройдена!")
                .font(.custom("Helvetica Neue", size: 28).bold())

            Text(topicTitle)
                .font(.subheadline)
                .foregroundColor(.secondary)

            // Stats
            HStack(spacing: 12) {
                ResultStat(value: "\(score)/\(total)", label: "Верно",     color: .irbisSuccess)
                ResultStat(value: "\(accuracy)%",       label: "Точность", color: .irbisIndigo)
                ResultStat(value: "+\(xpGained)",       label: "XP",       color: .orange)
            }
            .padding(.horizontal)

            Spacer()

            // Buttons
            VStack(spacing: 12) {
                Button(action: dismiss) {
                    Text("Вернуться к темам")
                        .font(.headline.bold())
                        .frame(maxWidth: .infinity)
                        .frame(height: 52)
                        .background(Color.irbisIndigo)
                        .foregroundColor(.white)
                        .cornerRadius(16)
                }

                Button(action: retry) {
                    Label("Повторить", systemImage: "arrow.counterclockwise")
                        .font(.subheadline.bold())
                        .foregroundColor(.irbisIndigo)
                }
            }
            .padding(.horizontal)
            .padding(.bottom, 40)
        }
        .background(Color.irbisBg.ignoresSafeArea())
    }
}

private struct ResultStat: View {
    let value: String
    let label: String
    let color: Color

    var body: some View {
        VStack(spacing: 6) {
            Text(value)
                .font(.system(size: 22, weight: .black, design: .rounded))
                .foregroundColor(color)
            Text(label)
                .font(.caption.bold())
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(color.opacity(0.08))
        .cornerRadius(16)
    }
}

// ─── Ad interstitial overlay ───────────────────────────────────────────────

struct AdInterstitialView: View {
    @Binding var isShowing: Bool
    let onDismiss: () -> Void
    @State private var countdown = 5
    @State private var canSkip = false

    var body: some View {
        ZStack {
            Color.black.opacity(0.92).ignoresSafeArea()

            VStack(spacing: 20) {
                Text("РЕКЛАМА")
                    .font(.caption.bold())
                    .foregroundColor(.white.opacity(0.4))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal)

                // Ad placeholder
                VStack(spacing: 12) {
                    Text("📢")
                        .font(.system(size: 48))
                    Text("Место для рекламы")
                        .font(.headline.bold())
                        .foregroundColor(.white)
                    Text("Подключи AdMob в AppConfig.swift\nи добавь SDK через SPM")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.6))
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .frame(height: 250)
                .background(Color.white.opacity(0.08))
                .cornerRadius(20)
                .padding(.horizontal)

                Text("Реклама позволяет нам делать приложение бесплатным")
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.4))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }

            // Skip button
            VStack {
                HStack {
                    Spacer()
                    if canSkip {
                        Button {
                            isShowing = false
                            onDismiss()
                        } label: {
                            Label("Пропустить", systemImage: "xmark")
                                .font(.caption.bold())
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .background(Color.white)
                                .foregroundColor(.black)
                                .cornerRadius(20)
                        }
                        .transition(.scale.combined(with: .opacity))
                    } else {
                        Text("\(countdown)")
                            .font(.headline.bold())
                            .foregroundColor(.white)
                            .frame(width: 36, height: 36)
                            .background(Color.white.opacity(0.2))
                            .cornerRadius(18)
                    }
                }
                .padding()
                Spacer()
            }
        }
        .onAppear {
            countdown = 5
            canSkip   = false
            let timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { t in
                if countdown > 0 { countdown -= 1 }
                else { canSkip = true; t.invalidate() }
            }
            RunLoop.main.add(timer, forMode: .common)
        }
        .animation(.spring(), value: canSkip)
    }
}
