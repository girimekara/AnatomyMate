import Foundation
import StoreKit

/// Free / Pro limits defined by the product spec (2026-12-16).
/// Pronunciation, search, and two full regions stay free — the study
/// core must work before paying. Pro unlocks every region and
/// mixed-category quizzes.
enum UnlockLimits {
    /// Free: Shoulder & Arm and Hip & Thigh (28 muscles).
    /// Pro: all 72 muscles in all six regions.
    static func canAccess(region: Region, isPro: Bool) -> Bool {
        isPro || region.isFree
    }
    /// Free: quiz on the free regions, one category at a time.
    /// Pro: quiz on all regions with categories combined (a feature
    /// the original app's reviewers asked for in 2024).
    static func canUseMixedQuiz(isPro: Bool) -> Bool { isPro }
}

/// StoreKit 2 manager for the one-time (non-consumable) Pro unlock, $4.99.
/// No subscription. The product must be registered in App Store Connect
/// (and in AnatomyMate.storekit for local testing) before purchase works.
/// Mirrors the PathMate StoreManager pattern.
@MainActor
final class StoreManager: ObservableObject {
    static let proProductID = "com.anatomymate.pro.unlock"

    @Published private(set) var isPro = false
    @Published private(set) var product: Product?
    @Published var purchaseMessage: String?

    private var updatesTask: Task<Void, Never>? = nil

    init() {
        updatesTask = listenForTransactions()
        Task { await loadProduct() }
    }

    deinit {
        updatesTask?.cancel()
    }

    func loadProduct() async {
        do {
            let products = try await Product.products(for: [Self.proProductID])
            product = products.first
        } catch {
            purchaseMessage = error.localizedDescription
        }
        await refreshEntitlements()
    }

    func refreshEntitlements() async {
        var owned = false
        for await result in StoreKit.Transaction.currentEntitlements {
            if case .verified(let transaction) = result, transaction.productID == Self.proProductID {
                owned = true
            }
        }
        isPro = owned
    }

    func purchase() async {
        guard let product else {
            purchaseMessage = AppLanguage.stored.string("The Pro product is not available yet.")
            return
        }
        do {
            let result = try await product.purchase()
            switch result {
            case .success(let verification):
                if case .verified(let transaction) = verification {
                    await transaction.finish()
                    isPro = true
                }
            case .userCancelled, .pending:
                break
            @unknown default:
                break
            }
        } catch {
            purchaseMessage = error.localizedDescription
        }
    }

    func restorePurchases() async {
        do {
            try await AppStore.sync()
        } catch {
            purchaseMessage = error.localizedDescription
        }
        await refreshEntitlements()
    }

    private func listenForTransactions() -> Task<Void, Never> {
        Task(priority: .background) {
            for await result in StoreKit.Transaction.updates {
                if case .verified(let transaction) = result {
                    await transaction.finish()
                    await self.refreshEntitlements()
                }
            }
        }
    }
}
