// IrbisENT/Models/Question.swift

import Foundation

// ─── Question ──────────────────────────────────────────────────────────────

struct QuestionItem: Codable, Identifiable {
    let id: String
    let text: String
    let options: [String]
    let correct: Int
    let explanation: String
    let conspectus: String
}

// ─── Topic ─────────────────────────────────────────────────────────────────

struct TopicItem: Codable, Identifiable {
    let id: String
    let title: String
    let description: String
    let xpReward: Int
    let questions: [QuestionItem]
}

// ─── Subject ───────────────────────────────────────────────────────────────

struct SubjectItem: Codable, Identifiable {
    let id: String
    let name: String
    let emoji: String
    let gradient: [String]
    var premium: Bool?
    let topics: [TopicItem]

    var isPremium: Bool { premium == true }
    var totalXP: Int    { topics.reduce(0) { $0 + $1.xpReward } }
}

// ─── Questions root ────────────────────────────────────────────────────────

struct QuestionsData: Codable {
    let subjects: [SubjectItem]
}

// ─── Wrong answer (error archive) ─────────────────────────────────────────

struct WrongAnswer: Codable, Identifiable {
    let id: String
    let questionText: String
    let correctAnswer: String
    let subject: String
    let topic: String
    let explanation: String
    let date: Date
}
