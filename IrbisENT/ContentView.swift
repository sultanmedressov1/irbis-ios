// IrbisENT/ContentView.swift

import SwiftUI

struct ContentView: View {
    @EnvironmentObject var supabase: SupabaseService
    @State private var selectedTab = 0

    var body: some View {
        Group {
            if supabase.isLoading {
                SplashView()
            } else {
                MainTabView(selectedTab: $selectedTab)
            }
        }
    }
}

// ─── Splash ───────────────────────────────────────────────────────────────

struct SplashView: View {
    var body: some View {
        ZStack {
            Color.irbisIndigo.ignoresSafeArea()
            VStack(spacing: 16) {
                Text("🐆")
                    .font(.system(size: 80))
                Text("Ирбис ЕНТ")
                    .font(.custom("Helvetica Neue", size: 32).bold())
                    .foregroundColor(.white)
                ProgressView()
                    .tint(.white)
                    .padding(.top, 8)
            }
        }
    }
}

// ─── Tab bar ──────────────────────────────────────────────────────────────

struct MainTabView: View {
    @Binding var selectedTab: Int
    @EnvironmentObject var subscription: SubscriptionService

    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView()
                .tabItem {
                    Label("Главная", systemImage: "house.fill")
                }
                .tag(0)

            MapView()
                .tabItem {
                    Label("Предметы", systemImage: "map.fill")
                }
                .tag(1)

            SimulatorView()
                .tabItem {
                    Label("Симулятор", systemImage: "bolt.fill")
                }
                .tag(2)

            StatsView()
                .tabItem {
                    Label("Аналитика", systemImage: "chart.bar.fill")
                }
                .tag(3)

            ProfileView()
                .tabItem {
                    Label("Профиль", systemImage: "person.fill")
                }
                .tag(4)
        }
        .tint(.irbisIndigo)
    }
}
