import Foundation

/// The step of its startup a server is in, as its `subscribe_bootstrap_progress` messages name it
/// (`BootstrapPhase`).
public enum BootstrapPhase: String, CaseIterable, Sendable {
    /// What is to be set up is being worked out.
    case preparing
    /// The integrations are being set up.
    case setup
    /// The integrations that took too long are waited for.
    case wrapUp = "wrap_up"
    /// What waits for the start is run.
    case starting
    case running
    /// A step this version does not know.
    case unknown

    /// The step a message names.
    public init(name: String?) {
        self = name.flatMap(Self.init(rawValue:)) ?? .unknown
    }

    /// Where the step is in a startup (`PHASE_ORDER`), earliest first; a step this version does
    /// not know is before them all, so that the core's state is believed over it.
    var order: Int {
        switch self {
        case .unknown: -1
        case .preparing: 0
        case .setup: 1
        case .wrapUp: 2
        case .starting: 3
        case .running: 4
        }
    }
}
