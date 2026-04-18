// IrbisENT/Services/SupabaseService.swift
//
// Работает напрямую через Supabase REST API (URLSession).
// Не требует сторонних зависимостей — только стандартная библиотека Swift.

import Foundation
import Combine

// ─── Auth response models ──────────────────────────────────────────────────

private struct AuthResponse: Codable {
    let accessToken: String
    let refreshToken: String
    let user: SupabaseUser

    enum CodingKeys: String, CodingKey {
        case accessToken  = "access_token"
        case refreshToken = "refresh_token"
        case user
    }
}

struct SupabaseUser: Codable {
    let id: String
    let email: String?
    let userMetadata: UserMetadata?

    struct UserMetadata: Codable {
        let fullName: String?
        let avatarUrl: String?
        let preferredUsername: String?

        enum CodingKeys: String, CodingKey {
            case fullName = "full_name"
            case avatarUrl = "avatar_url"
            case preferredUsername = "preferred_username"
        }
    }

    enum CodingKeys: String, CodingKey {
        case id, email
        case userMetadata = "user_metadata"
    }
}

// ─── Session storage ───────────────────────────────────────────────────────

private struct StoredSession: Codable {
    let accessToken: String
    let refreshToken: String
    let userId: String
    let email: String?
}

// ─── Main service ──────────────────────────────────────────────────────────

@MainActor
final class SupabaseService: ObservableObject {

    static let shared = SupabaseService()

    @Published var currentUser: SupabaseUser?
    @Published var isLoading = true

    private let baseURL: String
    private let anonKey: String
    private var accessToken: String?

    // UserDefaults key for session persistence
    private let sessionKey = "irbis_session"

    init() {
        self.baseURL = AppConfig.supabaseURL
        self.anonKey = AppConfig.supabaseAnonKey
        loadStoredSession()
    }

    // ─── Session helpers ──────────────────────────────────────────────────

    private func loadStoredSession() {
        guard let data = UserDefaults.standard.data(forKey: sessionKey),
              let session = try? JSONDecoder().decode(StoredSession.self, from: data)
        else {
            isLoading = false
            return
        }
        accessToken = session.accessToken
        currentUser = SupabaseUser(
            id: session.userId,
            email: session.email,
            userMetadata: nil
        )
        isLoading = false
    }

    private func storeSession(_ auth: AuthResponse) {
        accessToken = auth.accessToken
        currentUser = auth.user
        let session = StoredSession(
            accessToken:  auth.accessToken,
            refreshToken: auth.refreshToken,
            userId:       auth.user.id,
            email:        auth.user.email
        )
        if let data = try? JSONEncoder().encode(session) {
            UserDefaults.standard.set(data, forKey: sessionKey)
        }
    }

    func signOut() {
        accessToken = nil
        currentUser = nil
        UserDefaults.standard.removeObject(forKey: sessionKey)
    }

    // ─── Auth endpoints ───────────────────────────────────────────────────

    /// Регистрация по логину (username → username@irbis.kz)
    func signUp(username: String, password: String) async throws {
        let email = username.lowercased() + AppConfig.emailDomain
        let body: [String: Any] = [
            "email":    email,
            "password": password,
            "data":     ["preferred_username": username.lowercased()]
        ]
        let response: AuthResponse = try await post(
            path: "/auth/v1/signup",
            body: body,
            useAnonKey: true
        )
        storeSession(response)
    }

    /// Вход по логину
    func signIn(username: String, password: String) async throws {
        let email = username.lowercased() + AppConfig.emailDomain
        let body: [String: Any] = [
            "email":      email,
            "password":   password,
            "grant_type": "password"
        ]
        let response: AuthResponse = try await post(
            path: "/auth/v1/token?grant_type=password",
            body: body,
            useAnonKey: true
        )
        storeSession(response)
    }

    // ─── Game state CRUD ──────────────────────────────────────────────────

    func loadGameState(userId: String) async throws -> GameStateRecord? {
        guard let token = accessToken else { return nil }
        return try? await get(
            path: "/rest/v1/game_states?user_id=eq.\(userId)&select=*",
            token: token
        )
    }

    func saveGameState(_ state: GameStateRecord, userId: String) async {
        guard let token = accessToken else { return }
        var body = try? JSONEncoder().encode(state)
        // Upsert — create or update
        var dict = (try? JSONSerialization.jsonObject(
            with: JSONEncoder().encode(state)) as? [String: Any]) ?? [:]
        dict["user_id"] = userId
        _ = try? await post(
            path: "/rest/v1/game_states?on_conflict=user_id",
            body: dict,
            token: token,
            method: "POST",
            extraHeaders: ["Prefer": "resolution=merge-duplicates"]
        ) as EmptyResponse
    }

    func addWrongAnswer(_ wa: WrongAnswer, userId: String) async {
        guard let token = accessToken else { return }
        let body: [String: Any] = [
            "user_id":        userId,
            "question_id":    wa.id,
            "question_text":  wa.questionText,
            "correct_answer": wa.correctAnswer,
            "subject":        wa.subject,
            "topic":          wa.topic,
            "explanation":    wa.explanation
        ]
        _ = try? await post(
            path: "/rest/v1/wrong_answers",
            body: body,
            token: token
        ) as EmptyResponse
    }

    func loadWrongAnswers(userId: String) async throws -> [WrongAnswer] {
        guard let token = accessToken else { return [] }
        struct Row: Codable {
            let question_id: String
            let question_text: String
            let correct_answer: String
            let subject: String
            let topic: String
            let explanation: String
            let created_at: String
        }
        let rows: [Row] = try await get(
            path: "/rest/v1/wrong_answers?user_id=eq.\(userId)&order=created_at.desc&limit=50",
            token: token
        )
        let formatter = ISO8601DateFormatter()
        return rows.map {
            WrongAnswer(
                id:            $0.question_id,
                questionText:  $0.question_text,
                correctAnswer: $0.correct_answer,
                subject:       $0.subject,
                topic:         $0.topic,
                explanation:   $0.explanation,
                date:          formatter.date(from: $0.created_at) ?? Date()
            )
        }
    }

    func loadSubscriptionStatus(userId: String) async -> String? {
        guard let token = accessToken else { return nil }
        struct Row: Codable { let subscription_status: String? }
        let rows: [Row]? = try? await get(
            path: "/rest/v1/profiles?id=eq.\(userId)&select=subscription_status",
            token: token
        )
        return rows?.first?.subscription_status
    }

    // ─── Generic HTTP helpers ─────────────────────────────────────────────

    private struct EmptyResponse: Codable {}

    @discardableResult
    private func post<T: Decodable>(
        path: String,
        body: [String: Any],
        token: String? = nil,
        method: String = "POST",
        extraHeaders: [String: String] = [:],
        useAnonKey: Bool = false
    ) async throws -> T {
        guard let url = URL(string: baseURL + path) else {
            throw URLError(.badURL)
        }
        var request = URLRequest(url: url)
        request.httpMethod = method
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(anonKey, forHTTPHeaderField: "apikey")

        if let tok = token {
            request.setValue("Bearer \(tok)", forHTTPHeaderField: "Authorization")
        } else if useAnonKey {
            request.setValue("Bearer \(anonKey)", forHTTPHeaderField: "Authorization")
        }

        for (k, v) in extraHeaders {
            request.setValue(v, forHTTPHeaderField: k)
        }

        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, response) = try await URLSession.shared.data(for: request)

        if let http = response as? HTTPURLResponse, http.statusCode >= 400 {
            let msg = String(data: data, encoding: .utf8) ?? "Unknown error"
            throw NSError(domain: "Supabase", code: http.statusCode,
                          userInfo: [NSLocalizedDescriptionKey: translateError(msg)])
        }

        if T.self == EmptyResponse.self, data.isEmpty {
            return EmptyResponse() as! T
        }

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return try decoder.decode(T.self, from: data)
    }

    private func get<T: Decodable>(path: String, token: String) async throws -> T {
        guard let url = URL(string: baseURL + path) else {
            throw URLError(.badURL)
        }
        var request = URLRequest(url: url)
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(anonKey,                     forHTTPHeaderField: "apikey")
        request.setValue("Bearer \(token)",           forHTTPHeaderField: "Authorization")

        let (data, _) = try await URLSession.shared.data(for: request)
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return try decoder.decode(T.self, from: data)
    }

    // ─── Error translation ────────────────────────────────────────────────

    private func translateError(_ msg: String) -> String {
        if msg.contains("Invalid login credentials")  { return "Неверный логин или пароль" }
        if msg.contains("User already registered")     { return "Этот логин уже занят" }
        if msg.contains("Password should be")          { return "Пароль минимум 6 символов" }
        if msg.contains("Database error")              { return "Ошибка БД: выполни schema.sql в Supabase" }
        if msg.contains("Email not confirmed")         { return "Отключи 'Confirm email' в Supabase" }
        return msg
    }
}
