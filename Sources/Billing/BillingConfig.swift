import Foundation

/// Everything an app tells Billing about its subscription. Make one per app, usually as a `static let`.
///
///     extension BillingConfig {
///         static let myApp = BillingConfig(
///             subscriptionGroupID: "21234567",
///             productIDs: ["com.example.myapp.monthly"],
///             termsURL: URL(string: "https://example.com/terms")!,
///             privacyURL: URL(string: "https://example.com/privacy")!)
///     }
public struct BillingConfig: Sendable {
    /// The subscription group's ID from App Store Connect (a number, as a string).
    public var subscriptionGroupID: String
    /// Product IDs in that group that unlock the app. Any active one counts.
    public var productIDs: Set<String>
    /// Shown on the paywall, as Apple requires for auto-renewing subscriptions.
    public var termsURL: URL
    public var privacyURL: URL
    /// Optional: people whose original download was this build number (CFBundleVersion) or older
    /// keep access without paying, e.g. users of a version that was free. `nil` turns it off.
    /// Only applies to App Store downloads; TestFlight and Xcode builds always see the paywall.
    public var freeForOriginalBuildsUpTo: Int?

    public init(subscriptionGroupID: String,
                productIDs: Set<String>,
                termsURL: URL,
                privacyURL: URL,
                freeForOriginalBuildsUpTo: Int? = nil) {
        self.subscriptionGroupID = subscriptionGroupID
        self.productIDs = productIDs
        self.termsURL = termsURL
        self.privacyURL = privacyURL
        self.freeForOriginalBuildsUpTo = freeForOriginalBuildsUpTo
    }
}
