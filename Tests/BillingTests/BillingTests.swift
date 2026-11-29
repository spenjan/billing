import Testing
import Foundation
@testable import Billing

@MainActor
struct BillingTests {
    let config = BillingConfig(subscriptionGroupID: "1", productIDs: ["test.monthly"],
                               termsURL: URL(string: "https://example.com/terms")!,
                               privacyURL: URL(string: "https://example.com/privacy")!)

    @Test func bypassUnlocks() {
        let billing = Billing(config: config)
        #expect(!billing.hasAccess)
        billing.unlockForTesting()
        #expect(billing.hasAccess)
    }

    @Test func summaries() {
        #expect(Billing.Access.none.summary == "Not subscribed")
        #expect(Billing.Access.complimentary.summary == "Included free")
        #expect(Billing.Access.subscribed(productID: "x", renews: true, expires: nil).summary == "Active")
    }
}
