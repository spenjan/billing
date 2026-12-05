import StoreKit
import SwiftUI

#if os(iOS) || os(visionOS)
/// "Manage Subscription" for a settings screen: opens Apple's sheet to change or cancel.
public struct ManageSubscriptionButton: View {
    @State private var showing = false
    private let title: String

    /// Pass a title to replace the built-in, localized "Manage Subscription".
    public init(_ title: String? = nil) {
        self.title = title ?? String(localized: "Manage Subscription", bundle: .module)
    }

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
        case .unknown: return String(localized: "Checking…", bundle: .module)
        case .none: return String(localized: "Not subscribed", bundle: .module)
        case .complimentary: return String(localized: "Included free", bundle: .module)
        case .subscribed(_, let renews, let expires):
            guard let expires else { return String(localized: "Active", bundle: .module) }
            let date = expires.formatted(date: .abbreviated, time: .omitted)
            return renews ? String(localized: "Renews \(date)", bundle: .module) : String(localized: "Ends \(date)", bundle: .module)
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
