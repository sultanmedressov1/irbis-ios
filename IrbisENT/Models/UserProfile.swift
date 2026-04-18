// IrbisENT/Models/UserProfile.swift

import Foundation

// ─── User ──────────────────────────────────────────────────────────────────

struct UserProfile: Codable {
    let id: String
    var username: String?
    var displayName: String?
    var avatarURL: String?
    var subscriptionStatus: String?
    var subscriptionExpiresAt: Date?

    var isPremium: Bool {
        guard subscriptionStatus == "premium" else { return false }
        if let expires = subscriptionExpiresAt {
            return expires > Date()
        }
        return true
    }

    enum CodingKeys: String, CodingKey {
        case id
        case username
        case displayName         = "display_name"
        case avatarURL           = "avatar_url"
        case subscriptionStatus  = "subscription_status"
        case subscriptionExpiresAt = "subscription_expires_at"
    }
}

// ─── Game state (synced to Supabase) ──────────────────────────────────────

struct GameStateRecord: Codable {
    var xp: Int
    var hearts: Int
    var maxHearts: Int
    var streak: Int
    var lastActiveDate: String
    var totalAnswered: Int
    var totalCorrect: Int
    var completedTopics: [String]

    enum CodingKeys: String, CodingKey {
        case xp, hearts, streak
        case maxHearts       = "max_hearts"
        case lastActiveDate  = "last_active_date"
        case totalAnswered   = "total_answered"
        case totalCorrect    = "total_correct"
        case completedTopics = "completed_topics"
    }
}
