import Foundation
import Observation
import StoreKit

/// StoreKit 2 placeholder for future in-app purchases (e.g. "Remove Ads", premium litter box skins).
///
/// STUB ONLY. `isEnabled` is `false`, so nothing talks to the App Store yet.
/// TODO(iap):
///   1. Create the products in App Store Connect and replace the placeholder IDs below.
///   2. Add a `.storekit` configuration file for local testing and attach it to the scheme.
///   3. Flip `isEnabled`, then gate features on `isPurchased(_:)`.
@MainActor
@Observable
final class StoreService {
    enum ProductID: String, CaseIterable {
        // TODO(iap): placeholder IDs; these do not exist in App Store Connect.
        case removeAds = "com.example.poopsweeper.TODO.removeads"
        case premiumSkins = "com.example.poopsweeper.TODO.premiumskins"
    }

    static let isEnabled = false

    private(set) var products: [Product] = []
    private(set) var purchasedProductIDs: Set<String> = []

    @ObservationIgnored private var updatesTask: Task<Void, Never>?

    func isPurchased(_ id: ProductID) -> Bool {
        purchasedProductIDs.contains(id.rawValue)
    }

    func start() async {
        guard Self.isEnabled, updatesTask == nil else { return }
        updatesTask = Task { [weak self] in
            for await update in Transaction.updates {
                await self?.handle(update)
            }
        }
        await loadProducts()
        await refreshEntitlements()
    }

    func loadProducts() async {
        guard Self.isEnabled else { return }
        do {
            products = try await Product.products(for: ProductID.allCases.map(\.rawValue))
        } catch {
            products = []
        }
    }

    func purchase(_ product: Product) async throws {
        guard Self.isEnabled else { return }
        let result = try await product.purchase()
        if case .success(let verification) = result {
            await handle(verification)
        }
    }

    func restorePurchases() async {
        guard Self.isEnabled else { return }
        try? await AppStore.sync()
        await refreshEntitlements()
    }

    private func refreshEntitlements() async {
        var purchased: Set<String> = []
        for await entitlement in Transaction.currentEntitlements {
            if case .verified(let transaction) = entitlement, transaction.revocationDate == nil {
                purchased.insert(transaction.productID)
            }
        }
        purchasedProductIDs = purchased
    }

    private func handle(_ verification: VerificationResult<Transaction>) async {
        guard case .verified(let transaction) = verification else { return }
        if transaction.revocationDate == nil {
            purchasedProductIDs.insert(transaction.productID)
        } else {
            purchasedProductIDs.remove(transaction.productID)
        }
        await transaction.finish()
    }
}
