// IrbisENT/Services/AdMobService.swift
//
// Управляет рекламой AdMob.
// Баннеры показываются бесплатным пользователям внизу экрана.
// Интерстишиал показывается после прохождения теста/симулятора.
//
// SETUP: В Xcode добавь Google Mobile Ads SDK через SPM:
// https://github.com/googleads/swift-package-manager-google-mobile-ads

import Foundation
import GoogleMobileAds  // <- добавить через SPM

@MainActor
final class AdMobService: ObservableObject {

    static let shared = AdMobService()

    @Published var interstitialAd: GADInterstitialAd?
    @Published var isInterstitialReady = false

    func initialize() {
        GADMobileAds.sharedInstance().start()
        loadInterstitial()
    }

    func loadInterstitial() {
        Task {
            do {
                interstitialAd = try await GADInterstitialAd.load(
                    withAdUnitID: AppConfig.admobInterstitialID,
                    request: GADRequest()
                )
                isInterstitialReady = true
            } catch {
                print("[AdMob] Interstitial failed to load: \(error)")
                isInterstitialReady = false
            }
        }
    }

    func showInterstitial(from viewController: UIViewController, completion: @escaping () -> Void) {
        guard !SubscriptionService.shared.isPremium else {
            completion()
            return
        }
        guard let ad = interstitialAd else {
            completion()
            return
        }

        let delegate = InterstitialDelegate(completion: {
            completion()
            self.loadInterstitial() // предзагружаем следующий
        })
        ad.fullScreenContentDelegate = delegate
        ad.present(fromRootViewController: viewController)
    }

    // ─── Delegate ─────────────────────────────────────────────────────────
    private class InterstitialDelegate: NSObject, GADFullScreenContentDelegate {
        let completion: () -> Void
        init(completion: @escaping () -> Void) { self.completion = completion }

        func adDidDismissFullScreenContent(_ ad: GADFullScreenPresentingAd) {
            completion()
        }
        func ad(_ ad: GADFullScreenPresentingAd, didFailToPresentFullScreenContentWithError error: Error) {
            completion()
        }
    }
}

// ─── Banner SwiftUI View ──────────────────────────────────────────────────

import SwiftUI

struct AdBannerView: UIViewRepresentable {
    func makeUIView(context: Context) -> GADBannerView {
        let banner = GADBannerView(adSize: GADAdSizeBanner)
        banner.adUnitID = AppConfig.admobBannerID
        banner.rootViewController = UIApplication.shared
            .connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .first?.windows.first?.rootViewController
        banner.load(GADRequest())
        return banner
    }

    func updateUIView(_ uiView: GADBannerView, context: Context) {}
}

// ─── Вспомогательный modifier ─────────────────────────────────────────────

struct WithAdBanner: ViewModifier {
    @ObservedObject var sub = SubscriptionService.shared

    func body(content: Content) -> some View {
        VStack(spacing: 0) {
            content
            if !sub.isPremium {
                AdBannerView()
                    .frame(height: 50)
                    .background(Color.white)
            }
        }
    }
}

extension View {
    func withAdBanner() -> some View {
        modifier(WithAdBanner())
    }
}
