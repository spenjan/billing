# Billing

A small Swift package that adds an App Store subscription to an app: Apple's paywall,
Restore Purchases, and a gate that shows the app only to people who are subscribed.

StoreKit 2 only. No server, no accounts, no third-party service, and nothing to pay for
beyond Apple's commission. Entitlements are verified on the device and work offline.

Used by: [Listen](https://github.com/spenjan/listen) ($0.99/month).

## Add it to an app

1. In Xcode: File › Add Package Dependencies › `https://github.com/spenjan/billing`, branch `main`
   (or a tag once there are releases). Add the `Billing` library to the app target.
2. Describe the subscription:

   ```swift
   import Billing

   extension BillingConfig {
       static let myApp = BillingConfig(
           subscriptionGroupID: "21234567",                 // App Store Connect › Subscriptions
           productIDs: ["com.example.myapp.monthly"],
           termsURL: URL(string: "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/")!,
           privacyURL: URL(string: "https://example.com/privacy")!)
   }
   ```

3. Gate the app:

   ```swift
   @main struct MyApp: App {
       @State private var billing = Billing(config: .myApp)

       var body: some Scene {
           WindowGroup {
               AccessGate(billing: billing) {
                   ContentView()
               } paywall: {
                   PaywallView(billing: billing) { Text("Unlock MyApp") }
               }
               .environment(billing)
           }
       }
   }
   ```

4. In Settings, show `billing.access.summary` and a `ManageSubscriptionButton()`.

For UI tests and screenshots, call `billing.unlockForTesting()`.

## App Store Connect, once per developer account

- Business › accept the **Paid Apps Agreement**, add a bank account and the tax form.
- Enroll in the **Small Business Program** (Apple keeps 15% instead of 30%).

## App Store Connect, once per app

1. App › Monetization › Subscriptions: create a subscription group, then an auto-renewable
   subscription in it (product ID, 1 month, price, a display name and description in English).
2. Add a Review screenshot of the paywall and Review notes for the subscription.
3. The first subscription must be submitted together with an app version: on the version page,
   under In-App Purchases and Subscriptions, select it before Submit for Review.
4. The app's description should say it requires a subscription, and the privacy policy and terms
   links must work (Apple's standard EULA is fine for terms).

## Testing

- TestFlight builds use the sandbox: subscribing is free and a month renews every 5 minutes.
- Xcode: add a StoreKit configuration file synced to the app (Xcode › File › New › StoreKit
  Configuration File › "Sync with App Store Connect") and select it in the scheme's Run options.

## Options

- `freeForOriginalBuildsUpTo`: give people who first downloaded build N or older the app free,
  e.g. when a free app starts charging. Read from Apple's signed `AppTransaction`, production only.
