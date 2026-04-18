// IrbisENT/Services/GameStore.swift

import Foundation
import Combine

@MainActor
final class GameStore: ObservableObject {

    static let shared = GameStore()

    // ─── Published state ──────────────────────────────────────────────────
    @Published var xp             = 0
    @Published var hearts         = 5
    @Published var maxHearts      = 5
    @Published var streak         = 0
    @Published var totalAnswered  = 0
    @Published var totalCorrect   = 0
    @Published var completedTopics: Set<String> = []
    @Published var wrongAnswers:    [WrongAnswer] = []

    // ─── Computed ─────────────────────────────────────────────────────────
    var accuracy: Int {
        guard totalAnswered > 0 else { return 0 }
        return Int((Double(totalCorrect) / Double(totalAnswered)) * 100)
    }

    var predictedScore: Int {
        min(140, 50 + (xp / 100) * 8 + (accuracy * 40 / 100))
    }

    var currentLevel: XPLevel {
        XPLevel.all.last { $0.minXP <= xp } ?? XPLevel.all[0]
    }

    // ─── UserDefaults keys ────────────────────────────────────────────────
    private let defaults = UserDefaults.standard
    private let stateKey = "irbis_gamestate"

    private var saveTimer: Task<Void, Never>?

    // ─── Init ─────────────────────────────────────────────────────────────

    init() {
        loadLocal()
        applyStreakLogic()
    }

    // ─── Streak ───────────────────────────────────────────────────────────

    private func applyStreakLogic() {
        let today = dayString(Date())
        let last  = defaults.string(forKey: "irbis_lastActiveDate") ?? today

        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        guard let todayDate = formatter.date(from: today),
              let lastDate  = formatter.date(from: last) else { return }

        let diff = Calendar.current.dateComponents([.day], from: lastDate, to: todayDate).day ?? 0

        if diff == 1 {
            streak += 1
            defaults.set(today, forKey: "irbis_lastActiveDate")
        } else if diff > 1 {
            streak = 1
            defaults.set(today, forKey: "irbis_lastActiveDate")
        } else {
            defaults.set(today, forKey: "irbis_lastActiveDate")
        }
    }

    // ─── Actions ──────────────────────────────────────────────────────────

    func recordCorrect() {
        xp           += 10
        totalAnswered += 1
        totalCorrect  += 1
        scheduleSave()
    }

    func recordWrong(question: QuestionItem, subjectName: String, topicName: String) {
        totalAnswered += 1
        if !SubscriptionService.shared.isPremium {
            hearts = max(0, hearts - 1)
        }
        let wa = WrongAnswer(
            id:            question.id,
            questionText:  question.text,
            correctAnswer: question.options[question.correct],
            subject:       subjectName,
            topic:         topicName,
            explanation:   question.explanation,
            date:          Date()
        )
        wrongAnswers = ([wa] + wrongAnswers).prefix(50).map { $0 }
        scheduleSave()

        // Async save to Supabase
        Task {
            if let userId = SupabaseService.shared.currentUser?.id {
                await SupabaseService.shared.addWrongAnswer(wa, userId: userId)
            }
        }
    }

    func completeTopic(_ topicId: String, xpReward: Int) {
        guard !completedTopics.contains(topicId) else { return }
        completedTopics.insert(topicId)
        xp += xpReward
        scheduleSave()
    }

    func refillHearts() {
        hearts = maxHearts
        scheduleSave()
    }

    func addXP(_ amount: Int) {
        xp += amount
        scheduleSave()
    }

    func resetAll() {
        xp = 0; hearts = maxHearts; streak = 0
        totalAnswered = 0; totalCorrect = 0
        completedTopics = []; wrongAnswers = []
        defaults.removeObject(forKey: stateKey)
        defaults.removeObject(forKey: "irbis_lastActiveDate")
    }

    // ─── Persistence (UserDefaults) ───────────────────────────────────────

    private func scheduleSave() {
        saveTimer?.cancel()
        saveTimer = Task {
            try? await Task.sleep(nanoseconds: 500_000_000) // 0.5s debounce
            if !Task.isCancelled { saveLocal() }
        }

        // Debounced Supabase sync
        Task {
            try? await Task.sleep(nanoseconds: 1_000_000_000) // 1s
            if let userId = SupabaseService.shared.currentUser?.id {
                await syncToSupabase(userId: userId)
            }
        }
    }

    private struct LocalState: Codable {
        var xp, hearts, maxHearts, streak, totalAnswered, totalCorrect: Int
        var completedTopics: [String]
        var wrongAnswers: [WrongAnswer]
    }

    private func saveLocal() {
        let state = LocalState(
            xp: xp, hearts: hearts, maxHearts: maxHearts, streak: streak,
            totalAnswered: totalAnswered, totalCorrect: totalCorrect,
            completedTopics: Array(completedTopics),
            wrongAnswers: Array(wrongAnswers.prefix(50))
        )
        if let data = try? JSONEncoder().encode(state) {
            defaults.set(data, forKey: stateKey)
        }
    }

    private func loadLocal() {
        guard let data  = defaults.data(forKey: stateKey),
              let state = try? JSONDecoder().decode(LocalState.self, from: data)
        else { return }
        xp             = state.xp
        hearts         = state.hearts
        maxHearts      = state.maxHearts
        streak         = state.streak
        totalAnswered  = state.totalAnswered
        totalCorrect   = state.totalCorrect
        completedTopics = Set(state.completedTopics)
        wrongAnswers   = state.wrongAnswers
    }

    // ─── Supabase sync ────────────────────────────────────────────────────

    func loadFromSupabase(userId: String) async {
        guard let record = try? await SupabaseService.shared.loadGameState(userId: userId)
        else { return }
        xp            = record.xp
        hearts        = record.hearts
        maxHearts     = record.maxHearts
        streak        = record.streak
        totalAnswered = record.totalAnswered
        totalCorrect  = record.totalCorrect
        completedTopics = Set(record.completedTopics)
        saveLocal()

        if let was = try? await SupabaseService.shared.loadWrongAnswers(userId: userId) {
            wrongAnswers = was
        }
    }

    private func syncToSupabase(userId: String) async {
        let record = GameStateRecord(
            xp: xp, hearts: hearts, maxHearts: maxHearts, streak: streak,
            lastActiveDate: dayString(Date()),
            totalAnswered: totalAnswered, totalCorrect: totalCorrect,
            completedTopics: Array(completedTopics)
        )
        await SupabaseService.shared.saveGameState(record, userId: userId)
    }

    private func dayString(_ date: Date) -> String {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        return f.string(from: date)
    }
}

// ─── XP Levels ────────────────────────────────────────────────────────────

struct XPLevel {
    let level: Int
    let label: String
    let emoji: String
    let minXP: Int

    static let all: [XPLevel] = [
        XPLevel(level: 1, label: "Новичок",  emoji: "🌱", minXP: 0),
        XPLevel(level: 2, label: "Ученик",   emoji: "📖", minXP: 200),
        XPLevel(level: 3, label: "Знаток",   emoji: "🧠", minXP: 500),
        XPLevel(level: 4, label: "Мастер",   emoji: "⭐", minXP: 1000),
        XPLevel(level: 5, label: "Чемпион",  emoji: "🏆", minXP: 2000),
    ]
}
