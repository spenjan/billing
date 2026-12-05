import StoreKit
import SwiftUI

#if os(iOS) || os(visionOS)
/// "Manage Subscription" for a settings screen: opens Apple's sheet to change or cancel.
public struct ManageSubscriptionButton: View {
    @State private var showing = false
    private let title: String

    public init(_ title: String = "Manage Subscription") { self.title = title }

    public var body: some View {
        Button(title) { showing = true }
            .manageSubscriptionsSheet(isPresented: $showing)
    }
}
#endif

public extension Billing.Access {
    /// A one-line description for a settings screen, e.g. "Renews Dec 29, 2026".
    var summary: String {
        switch self {
        case .unknown: return "Checking…"
        case .none: return "Not subscribed"
        case .complimentary: return "Included free"
        case .subscribed(_, let renews, let expires):
            guard let expires else { return "Active" }
            let date = expires.formatted(date: .abbreviated, time: .omitted)
            return renews ? "Renews \(date)" : "Ends \(date)"
        }
    }
}

public extension Billing {
    /// The App Store name of the plan the person is on ("Listen annual"), once products have loaded.
    var planName: String? {
        guard case .subscribed(let id, _, _) = access else { return nil }
        return products.first { $0.id == id }?.displayName
    }
}
