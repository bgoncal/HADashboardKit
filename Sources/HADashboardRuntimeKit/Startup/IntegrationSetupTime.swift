import Foundation

/// How long an integration's setup takes or took: in a startup's progress, the seconds since the
/// oldest of its setups started; in the server's `integration/setup_info`, the seconds its setup
/// took (`IntegrationSetup`).
public struct IntegrationSetupTime: Identifiable, Equatable, Sendable {
    public var domain: String
    public var seconds: Double

    public var id: String { domain }

    public init(domain: String, seconds: Double) {
        self.domain = domain
        self.seconds = seconds
    }

    /// `MAX_SLOWEST`: how many of the slowest integrations the startup details list.
    public static let slowestLimit = 10

    /// The integrations whose setup took the longest, slowest first, from the server's answer to
    /// `integration/setup_info`. Those it gives no time for are left out.
    public static func slowest(from value: HADashboardValue, limit: Int = slowestLimit) -> [IntegrationSetupTime] {
        let setups = (value.arrayValue ?? []).compactMap { setup -> IntegrationSetupTime? in
            guard let domain = setup["domain"]?.stringValue, let seconds = setup["seconds"]?.doubleValue else {
                return nil
            }
            return IntegrationSetupTime(domain: domain, seconds: seconds)
        }
        return Array(setups.sorted(by: isSlower).prefix(limit))
    }

    /// Whether one is listed before another: the one that takes longer, and of two that take as
    /// long, the one whose domain comes first.
    static func isSlower(_ one: IntegrationSetupTime, _ other: IntegrationSetupTime) -> Bool {
        one.seconds == other.seconds ? one.domain < other.domain : one.seconds > other.seconds
    }
}
