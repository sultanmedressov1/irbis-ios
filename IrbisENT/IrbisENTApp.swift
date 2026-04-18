// IrbisENT/IrbisENTApp.swift

import SwiftUI

@main
struct IrbisENTApp: App {

    @StateObject private var supabase      = SupabaseService.shared
    @StateObject private var gameStore     = GameStore.shared
    @StateObject private var questions     = QuestionsService.shared
    @StateObject private var subscription  = SubscriptionService.shared

    init() {
        // Инициализировать AdMob при запуске
        AdMobService.shared.initialize()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(supabase)
                .environmentObject(gameStore)
                .environmentObject(questions)
                .environmentObject(subscription)
                .task {
                    // Загрузить вопросы
                    await questions.load()
                    // Если пользователь залогинен — загрузить прогресс из Supabase
                    if let userId = supabase.currentUser?.id {
                        await gameStore.loadFromSupabase(userId: userId)
                    }
                }
        }
    }
}
