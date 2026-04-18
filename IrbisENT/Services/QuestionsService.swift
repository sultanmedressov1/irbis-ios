// IrbisENT/Services/QuestionsService.swift

import Foundation

@MainActor
final class QuestionsService: ObservableObject {

    static let shared = QuestionsService()

    @Published var subjects: [SubjectItem] = []
    @Published var isLoading = true
    @Published var source: String = "local"   // "local" or "sheets"

    private var loaded = false

    func load() async {
        guard !loaded else { return }
        loaded = true

        // 1. Сначала показываем локальные данные (мгновенно)
        subjects = loadLocal()
        isLoading = false

        // 2. Пробуем загрузить из Google Sheets в фоне
        if let sheetsSubjects = await loadFromSheets() {
            subjects = sheetsSubjects
            source = "sheets"
        }
    }

    // ─── Local JSON (из бандла приложения) ───────────────────────────────

    private func loadLocal() -> [SubjectItem] {
        guard let url  = Bundle.main.url(forResource: "questions", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let root = try? JSONDecoder().decode(QuestionsData.self, from: data)
        else { return [] }
        return root.subjects
    }

    // ─── Google Sheets CSV ────────────────────────────────────────────────

    private func loadFromSheets() async -> [SubjectItem]? {
        guard let url = URL(string: AppConfig.sheetsCsvURL) else { return nil }

        do {
            var request = URLRequest(url: url, cachePolicy: .reloadIgnoringLocalCacheData)
            let (data, _) = try await URLSession.shared.data(for: request)
            guard let csv = String(data: data, encoding: .utf8) else { return nil }
            let rows = parseCSV(csv)
            guard rows.count > 1 else { return nil }
            let parsed = sheetsRowsToSubjects(rows)
            guard !parsed.isEmpty else { return nil }
            return parsed
        } catch {
            print("[QuestionsService] Sheets error: \(error)")
            return nil
        }
    }

    // ─── CSV Parser ───────────────────────────────────────────────────────

    private func parseCSV(_ csv: String) -> [[String]] {
        var rows: [[String]] = []
        var row: [String] = []
        var cur = ""
        var inQuote = false
        let chars = Array(csv)

        for i in 0..<chars.count {
            let ch = chars[i]
            if ch == "\"" {
                if inQuote && i + 1 < chars.count && chars[i+1] == "\"" {
                    cur.append("\"")
                } else {
                    inQuote.toggle()
                }
            } else if ch == "," && !inQuote {
                row.append(cur.trimmingCharacters(in: .whitespaces))
                cur = ""
            } else if (ch == "\n" || ch == "\r") && !inQuote {
                if !cur.isEmpty || !row.isEmpty {
                    row.append(cur.trimmingCharacters(in: .whitespaces))
                    rows.append(row)
                    row = []
                    cur = ""
                }
            } else {
                cur.append(ch)
            }
        }
        if !cur.isEmpty || !row.isEmpty {
            row.append(cur.trimmingCharacters(in: .whitespaces))
            rows.append(row)
        }
        return rows
    }

    private let subjectMeta: [String: (id: String, emoji: String, premium: Bool)] = [
        "История Казахстана":         ("kaz-hist",   "🏰",  false),
        "Всемирная история":          ("world-hist",  "🌍",  false),
        "Математическая грамотность": ("math",        "📐",  false),
        "Грамотность чтения":         ("reading",     "📖",  false),
        "Биология":                   ("biology",     "🧬",  true),
        "Химия":                      ("chemistry",   "⚗️",   true),
        "Физика":                     ("physics",     "⚡",  true),
        "Казахский язык":             ("kaz-lang",    "🇰🇿", true),
        "Математика":                 ("math",        "📐",  false),
    ]

    private func sheetsRowsToSubjects(_ rows: [[String]]) -> [SubjectItem] {
        let dataRows = rows.dropFirst().filter { $0.count >= 10 && !($0[3].isEmpty) }
        var subjectsDict: [String: (info: (id: String, emoji: String, premium: Bool),
                                    name: String, topics: [String: (TopicItem, Int)])] = [:]
        var subjectOrder: [String] = []
        var topicOrder:   [String: [String]] = [:]

        for (idx, row) in dataRows.enumerated() {
            let sName    = row[0].trimmingCharacters(in: .whitespaces)
            let tTitle   = row[1].trimmingCharacters(in: .whitespaces)
            let tId      = row[2].trimmingCharacters(in: .whitespaces)
            let qText    = row[3].trimmingCharacters(in: .whitespaces)
            let optA     = row[4].trimmingCharacters(in: .whitespaces)
            let optB     = row[5].trimmingCharacters(in: .whitespaces)
            let optC     = row[6].trimmingCharacters(in: .whitespaces)
            let optD     = row[7].trimmingCharacters(in: .whitespaces)
            let corrStr  = row[8].trimmingCharacters(in: .whitespaces)
            let expl     = row[9].trimmingCharacters(in: .whitespaces)
            let cons     = row.count > 10 ? row[10].trimmingCharacters(in: .whitespaces) : ""
            let xpStr    = row.count > 11 ? row[11].trimmingCharacters(in: .whitespaces) : "50"
            let premStr  = row.count > 12 ? row[12].trimmingCharacters(in: .whitespaces) : "FALSE"

            let meta = subjectMeta[sName] ?? (
                sName.lowercased().replacingOccurrences(of: " ", with: "-"),
                "📚", false
            )
            let isPremium = premStr.uppercased() == "TRUE" || meta.premium
            let topicId   = tId.isEmpty ? "\(meta.id)-t\(idx)" : tId
            let correct   = min(3, max(0, Int(corrStr) ?? 0))
            let xp        = Int(xpStr) ?? 50

            let q = QuestionItem(
                id:          "s-\(topicId)-\(idx)",
                text:        qText,
                options:     [optA, optB, optC, optD],
                correct:     correct,
                explanation: expl,
                conspectus:  cons
            )

            if subjectsDict[meta.id] == nil {
                subjectsDict[meta.id] = (info: meta, name: sName, topics: [:])
                subjectOrder.append(meta.id)
                topicOrder[meta.id] = []
            }

            if subjectsDict[meta.id]!.topics[topicId] == nil {
                let t = TopicItem(id: topicId, title: tTitle,
                                  description: "", xpReward: xp, questions: [])
                subjectsDict[meta.id]!.topics[topicId] = (t, 0)
                topicOrder[meta.id]!.append(topicId)
            }

            let (topic, _) = subjectsDict[meta.id]!.topics[topicId]!
            let updated = TopicItem(id: topic.id, title: topic.title,
                                    description: topic.description,
                                    xpReward: topic.xpReward,
                                    questions: topic.questions + [q])
            subjectsDict[meta.id]!.topics[topicId] = (updated, 0)
        }

        return subjectOrder.compactMap { sid in
            guard let entry = subjectsDict[sid] else { return nil }
            let topics = (topicOrder[sid] ?? []).compactMap { entry.topics[$0]?.0 }
            return SubjectItem(
                id: sid, name: entry.name,
                emoji: entry.info.emoji,
                gradient: [],
                premium: entry.info.premium,
                topics: topics
            )
        }
    }

    // ─── Helpers ──────────────────────────────────────────────────────────

    func subject(id: String) -> SubjectItem? {
        subjects.first { $0.id == id }
    }

    func topic(subjectId: String, topicId: String) -> TopicItem? {
        subject(id: subjectId)?.topics.first { $0.id == topicId }
    }

    func allQuestions() -> [(question: QuestionItem, subjectName: String)] {
        subjects.flatMap { s in
            s.topics.flatMap { t in
                t.questions.map { ($0, s.name) }
            }
        }
    }
}
