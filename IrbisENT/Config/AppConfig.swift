// IrbisENT/Config/AppConfig.swift

import Foundation

enum AppConfig {

    // ─── Supabase ──────────────────────────────────────────────────────────
    static let supabaseURL     = "https://gjqmlrdrlvcasdgmcudu.supabase.co"
    static let supabaseAnonKey = "sb_publishable_7A5JiM9_M-RumvCKSlFDCA_1Djh-UXw"

    // ─── Google Sheets CSV ─────────────────────────────────────────────────
    // Замени на свою ссылку (File → Publish to web → CSV)
    static let sheetsCsvURL = "https://docs.google.com/spreadsheets/d/e/2PACX-1vSVu11WVR7mbeLB_CEYjxXDvHyv36X33qDZ9WpQTUHnwtgoKEPVCRrsBplX6bHQhnMRCh6-thgOPoDV/pub?output=csv"

    // ─── Google AdMob ──────────────────────────────────────────────────────
    // ТЕСТ ID — заменить на настоящие после регистрации в AdMob
    static let admobAppID          = "ca-app-pub-3940256099942544~1458002511" // test app ID
    static let admobBannerID       = "ca-app-pub-3940256099942544/2934735716" // test banner
    static let admobInterstitialID = "ca-app-pub-3940256099942544/4411468910" // test interstitial

    // ─── StoreKit — Product IDs ────────────────────────────────────────────
    // Должны совпадать с тем что создашь в App Store Connect
    static let productMonthly   = "kz.irbis.premium.monthly"    // 2990 ₸
    static let productQuarterly = "kz.irbis.premium.quarterly"  // 5990 ₸
    static let productYearly    = "kz.irbis.premium.yearly"     // 15990 ₸

    static let allProductIDs: Set<String> = [
        productMonthly, productQuarterly, productYearly
    ]

    // ─── App ───────────────────────────────────────────────────────────────
    static let appBundleID = "kz.irbis.app"
    static let emailDomain = "@irbis.kz"  // для username-based логина

    // Свободные предметы (не требуют Premium)
    static let freeSubjectIDs: Set<String> = [
        "kaz-hist", "world-hist", "math", "reading"
    ]
}
