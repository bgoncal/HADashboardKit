import Foundation

/// One message of the server's `subscribe_bootstrap_progress` subscription (`BootstrapProgress`):
/// how far its startup is. The server sends where it is at once, then again as it moves, the last
/// time once it runs.
public struct BootstrapProgress: Equatable, Sendable {
    public var phase: BootstrapPhase
    /// Seconds since the setup of the integrations started.
    public var elapsed: Double
    /// How many integrations the startup set out to set up, their dependencies among them; `nil`
    /// while that is being worked out.
    public var total: Int?
    /// How many integrations are done being set up, whether or not it worked.
    public var done: Int
    /// The domains of the integrations that failed to set up.
    public var failed: [String]
    /// The integrations being set up now: by domain, the seconds since the oldest of its setups
    /// started.
    public var active: [String: Double]

    public init(
        phase: BootstrapPhase,
        elapsed: Double = 0,
        total: Int? = nil,
        done: Int = 0,
        failed: [String] = [],
        active: [String: Double] = [:]
    ) {
        self.phase = phase
        self.elapsed = elapsed
        self.total = total
        self.done = done
        self.failed = failed
        self.active = active
    }

    /// A message as the server sent it. What it leaves out is taken as nothing: no time, no
    /// integrations, a total not known yet.
    public init(value: HADashboardValue) {
        let integrations = value["integrations"]
        self.init(
            phase: BootstrapPhase(name: value["phase"]?.stringValue),
            elapsed: value["elapsed"]?.doubleValue ?? 0,
            total: integrations?["total"]?.intValue,
            done: integrations?["done"]?.intValue ?? 0,
            failed: integrations?["failed"]?.stringArrayValue ?? [],
            active: (value["active"]?.objectValue ?? [:]).compactMapValues(\.doubleValue)
        )
    }
}
