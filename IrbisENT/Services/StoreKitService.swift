// IrbisENT/Services/StoreKitService.swift
//
// Использует StoreKit 2 (iOS 15+) — встроен в систему,
// никаких зависимостей не нужно.

import StoreKit
import Combine

@MainActor
final class SubscriptionService: ObservableObject {

    static let shared = SubscriptionService()

    @Published var products: [Product] = []
    @Published var isPremium = false
    @Published var isLoading = false
    @Published var purchaseError: String?

    private var updateTask: Task<Void, Never>?

    init() {
        // Слушаем транзакции в реальном времени
        updateTask = Task {
            for await result in Transaction.updates {
                await handle(result)
            }
        }
        Task { await checkStatus(); await loadProducts() }
    }

    deinit {
        updateTask?.cancel()
    }

    // ─── Load available products ──────────────────────────────────────────

    func loadProducts() async {
        isLoading = true
        do {
            products = try await Product.products(for: AppConfig.allProductIDs)
            // Sort: monthly → quarterly → yearly
            products.sort { a, b in
                let order = [AppConfig.productMonthly, AppConfig.productQuarterly, AppConfig.productYearly]
                let ai = order.firstIndex(of: a.id) ?? 99
                let bi = order.firstIndex(of: b.id) ?? 99
                return ai < bi
            }
        } catch {
            print("[StoreKit] loadProducts error: \(error)")
        }
        isLoading = false
    }

    // ─── Purchase ─────────────────────────────────────────────────────────

    func purchase(_ product: Product) async {
        isLoading     = true
        purchaseError = nil

        do {
            let result = try await product.purchase()

            switch result {
            case .success(let verification):
                await handle(verification)
                isLoading = false

            case .userCancelled:
                isLoading = false

            case .pending:
                // Покупка ждёт подтверждения (например, разрешение родителей)
                isLoading = false

            @unknown default:
                isLoading = false
            }
        } catch {
            purchaseError = "Ошибка покупки: \(error.localizedDescription)"
            isLoading = false
        }
    }

    // ─── Restore purchases ────────────────────────────────────────────────

    func restorePurchases() async {
        isLoading = true
        do {
            try await AppStore.sync()
            await checkStatus()
        } catch {
            purchaseError = "Не удалось восстановить покупки"
        }
        isLoading = false
    }

    // ─── Check current status ─────────────────────────────────────────────

    func checkStatus() async {
        var hasPremium = false

        for productID in AppConfig.allProductIDs {
            if let result = await Transaction.currentEntitlement(for: productID) {
                switch result {
                case .verified(let transaction):
                    if transaction.revocationDate == nil {
                        hasPremium = true
                    }
                case .unverified:
                    break
                }
            }
        }

        isPremium = hasPremium
    }

    // ─── Handle verification ──────────────────────────────────────────────

    private func handle(_ result: VerificationResult<Transaction>) async {
        switch result {
        case .verified(let transaction):
            await transaction.finish()
            await checkStatus()

            // Sync premium status to Supabase
            if let userId = SupabaseService.shared.currentUser?.id {
                // In real app: update profiles.subscription_status in Supabase
                print("[StoreKit] Premium activated for user \(userId)")
            }

        case .unverified(_, let error):
            print("[StoreKit] Unverified transaction: \(error)")
        }
    }

    // ─── Helpers ──────────────────────────────────────────────────────────

    func product(id: String) -> Product? {
        products.first { $0.id == id }
    }

    var monthlyProduct:   Product? { product(id: AppConfig.productMonthly) }
    var quarterlyProduct: Product? { product(id: AppConfig.productQuarterly) }
    var yearlyProduct:    Product? { product(id: AppConfig.productYearly) }

    /// Отформатированная цена (напр. "2 990 ₸")
    func formattedPrice(_ product: Product) -> String {
        product.displayPrice
    }
}
