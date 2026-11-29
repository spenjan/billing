import StoreKit
import SwiftUI

/// Apple's own subscription screen (price, trial, renewal terms, Restore, Terms and Privacy links)
/// with your app's header on top. Using Apple's view keeps the legally required wording right
/// and is what App Review expects.
///
///     PaywallView(billing: billing) {
///         VStack { Image("Logo"); Text("Unlock MyApp") }
///     }
public struct PaywallView<Header: View>: View {
    private let billing: Billing
    private let header: Header

    public init(billing: Billing, @ViewBuilder header: () -> Header) {
        self.billing = billing
        self.header = header()
    }

    public var body: some View {
        let billing = billing
        return SubscriptionStoreView(groupID: billing.config.subscriptionGroupID) {
            header
        }
        .storeButton(.visible, for: .restorePurchases, .policies)
        .subscriptionStorePolicyDestination(url: billing.config.termsURL, for: .termsOfService)
        .subscriptionStorePolicyDestination(url: billing.config.privacyURL, for: .privacyPolicy)
        .onInAppPurchaseCompletion { _, result in
            if case .success(let purchase) = result { await billing.handle(purchase) }
        }
        .subscriptionStatusTask(for: billing.config.subscriptionGroupID) { _ in
            await billing.refresh()
        }
    }
}
