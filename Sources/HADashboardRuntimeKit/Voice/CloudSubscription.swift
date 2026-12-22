import Foundation

/// The subscription of the account signed in to Home Assistant Cloud (`SubscriptionInfo`,
/// `cloud/subscription`).
public struct CloudSubscription: Equatable, Sendable {
    public var humanDescription: String?
    public var provider: String?
    /// When the plan renews, or ends for one that was cancelled.
    public var planRenewalDate: Date?
    /// `nil` when the provider said nothing of it.
    public var status: CloudSubscriptionStatus?

    public init(
        humanDescription: String? = nil,
        provider: String? = nil,
        planRenewalDate: Date? = nil,
        status: CloudSubscriptionStatus? = nil
    ) {
        self.humanDescription = humanDescription
        self.provider = provider
        self.planRenewalDate = planRenewalDate
        self.status = status
    }

    public init(value: HADashboardValue) {
        self.init(
            humanDescription: value["human_description"]?.stringValue,
            provider: value["provider"]?.stringValue,
            // Seconds since 1970, as the frontend multiplies it by a thousand for a `Date`.
            planRenewalDate: value["plan_renewal_date"]?.doubleValue.map(Date.init(timeIntervalSince1970:)),
            status: value["subscription"]?["status"]?.stringValue
                .map { CloudSubscriptionStatus(rawValue: $0) ?? .unknown }
        )
    }
}
