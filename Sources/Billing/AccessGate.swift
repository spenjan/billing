import SwiftUI

/// Shows `content` to people with access and `paywall` to everyone else, and keeps checking
/// (at launch, and whenever the app comes back to the foreground).
///
///     AccessGate(billing: billing) {
///         ContentView()
///     } paywall: {
///         PaywallView(billing: billing) { MyHeader() }
///     }
public struct AccessGate<Content: View, Paywall: View, Loading: View>: View {
    private let billing: Billing
    private let content: () -> Content
    private let paywall: () -> Paywall
    private let loading: () -> Loading
    @Environment(\.scenePhase) private var scenePhase

    public init(billing: Billing,
                @ViewBuilder content: @escaping () -> Content,
                @ViewBuilder paywall: @escaping () -> Paywall,
                @ViewBuilder loading: @escaping () -> Loading) {
        self.billing = billing
        self.content = content
        self.paywall = paywall
        self.loading = loading
    }

    public var body: some View {
        Group {
            switch billing.access {
            case .unknown: loading()
            case .none: paywall()
            case .subscribed, .complimentary: content()
            }
        }
        .task { await billing.start() }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { Task { await billing.refresh() } }
        }
    }
}

public extension AccessGate where Loading == Color {
    init(billing: Billing,
         @ViewBuilder content: @escaping () -> Content,
         @ViewBuilder paywall: @escaping () -> Paywall) {
        self.init(billing: billing, content: content, paywall: paywall) { Color.clear }
    }
}
