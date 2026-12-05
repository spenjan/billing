import Foundation
import Observation
import StoreKit

/// Tracks whether the person may use the app, and keeps that up to date as purchases,
/// renewals, refunds and restores happen. Create one per app and share it.
///
/// Uses StoreKit 2 only: no server, no account, no third-party service. Apple verifies
/// transactions on the device, and entitlements work offline.
@MainActor
@Observable
public final class Billing {
    public enum Access: Equatable, Sendable {
        /// Still checking (the first moments after launch).
        case unknown
        /// Has an active subscription (including a free trial, a billing grace period, or Family Sharing).
        case subscribed(productID: String, renews: Bool, expires: Date?)
        /// Gets the app free under `BillingConfig.freeForOriginalBuildsUpTo`.
        case complimentary
        /// Needs to subscribe.
        case none
    }

    public let config: BillingConfig
    public private(set) var access: Access = .unknown
    /// The subscription products, cheapest first. Empty until loaded, or if the App Store can't be reached.
    public private(set) var products: [Product] = []

    public var hasAccess: Bool {
        switch access {
        case .subscribed, .complimentary: true
        case .unknown, .none: false
        }
    }

    /// For UI tests and screenshots: unlocks everything without asking StoreKit.
    public private(set) var bypass = false

    public func unlockForTesting() {
        bypass = true
        access = .complimentary
    }

    private var listener: Task<Void, Never>?
    private static let complimentaryKey = "Billing.complimentary"

    public init(config: BillingConfig) {
        self.config = config
        if UserDefaults.standard.bool(forKey: Self.complimentaryKey) { access = .complimentary }
    }

    /// Call once at launch (AccessGate does this for you). Safe to call again.
    public func start() async {
        if listener == nil {
            listener = Task { [weak self] in
                for await update in Transaction.updates {
                    if case .verified(let transaction) = update { await transaction.finish() }
                    await self?.refresh()
                }
            }
        }
        await refresh()
        await loadProducts()
    }

    /// Re-reads entitlements. Cheap and local; call it whenever the app becomes active.
    public func refresh() async {
        if bypass { access = .complimentary; return }
        if let active = await activeSubscription() {
            access = active
        } else if await isComplimentary() {
            access = .complimentary
        } else {
            access = .none
        }
    }

    public func loadProducts() async {
        guard products.isEmpty else { return }
        do {
            products = try await Product.products(for: config.productIDs).sorted { $0.price < $1.price }
        } catch {
            products = []
        }
    }

    /// Asks the App Store for this Apple Account's purchases. Shows a sign-in prompt if needed.
    public func restore() async throws {
        try await AppStore.sync()
        await refresh()
    }

    /// Handles the result of a purchase made through PaywallView or `product.purchase()`.
    public func handle(_ result: Product.PurchaseResult) async {
        if case .success(.verified(let transaction)) = result {
            await transaction.finish()
        }
        await refresh()
    }

    // MARK: - Private

    private func activeSubscription() async -> Access? {
        var best: Access?
        for await entitlement in Transaction.currentEntitlements {
            guard case .verified(let t) = entitlement,
                  config.productIDs.contains(t.productID),
                  t.revocationDate == nil else { continue }
            // No check of `expirationDate` against the clock: `currentEntitlements` only lists what
            // Apple still entitles, and in a billing grace period (card failed, Apple is retrying)
            // the date is already in the past while access must continue.
            let renews = await willRenew(t)
            best = .subscribed(productID: t.productID, renews: renews, expires: t.expirationDate)
            if renews { break }
        }
        return best
    }

    private func willRenew(_ transaction: Transaction) async -> Bool {
        guard let status = await transaction.subscriptionStatus,
              case .verified(let info) = status.renewalInfo else { return true }
        return info.willAutoRenew
    }

    private func isComplimentary() async -> Bool {
        if UserDefaults.standard.bool(forKey: Self.complimentaryKey) { return true }
        guard let upTo = config.freeForOriginalBuildsUpTo,
              let result = try? await AppTransaction.shared,
              case .verified(let app) = result,
              app.environment == .production,
              let build = Int(app.originalAppVersion),
              build <= upTo else { return false }
        UserDefaults.standard.set(true, forKey: Self.complimentaryKey)
        return true
    }
}
