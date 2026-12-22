import Foundation

/// What is shown of a server's startup: its progress as the server last said it, set against the
/// state its core is in. A value, not something drawn: the frontend's `StartupProgressView`.
public struct StartupProgressView: Equatable, Sendable {
    public var phase: BootstrapPhase
    /// The share of the integrations that are done being set up, `0...100`. It is not a share of
    /// the time a startup takes. `nil` when what shows it has to say only that work goes on.
    public var percent: Int?
    public var done: Int
    public var total: Int?
    /// Seconds since the setup of the integrations started; `nil` before the server said.
    public var elapsed: Double?
    /// The integrations being set up now, the one that has taken the longest first.
    public var active: [IntegrationSetupTime]
    /// The domains of the integrations that failed to set up.
    public var failed: [String]
    /// Whether the startup is over, which only the core's state says.
    public var finished: Bool

    public init(
        phase: BootstrapPhase,
        percent: Int? = nil,
        done: Int = 0,
        total: Int? = nil,
        elapsed: Double? = nil,
        active: [IntegrationSetupTime] = [],
        failed: [String] = [],
        finished: Bool = false
    ) {
        self.phase = phase
        self.percent = percent
        self.done = done
        self.total = total
        self.elapsed = elapsed
        self.active = active
        self.failed = failed
        self.finished = finished
    }

    /// `computeStartupProgress`: what to show for the progress the server last sent, `nil` before
    /// it sent any, while its core is in a state.
    public init(progress: BootstrapProgress?, coreState: ServerCoreState) {
        // The core's state is authoritative; the progress messages can lag behind it.
        let statePhase: BootstrapPhase? = switch coreState {
        case .running: .running
        case .starting: .starting
        default: nil
        }
        let messagePhase = progress?.phase ?? .preparing
        let phase = statePhase.flatMap { $0.order > messagePhase.order ? $0 : nil } ?? messagePhase
        let total = progress?.total
        let done = progress?.done ?? 0
        var percent: Int?
        if phase == .setup, let total, total != 0 {
            percent = min(100, Int((Double(done) / Double(total) * 100).rounded()))
        }
        self.init(
            phase: phase,
            percent: percent,
            done: done,
            total: total,
            elapsed: progress?.elapsed,
            active: (progress?.active ?? [:])
                .map { IntegrationSetupTime(domain: $0.key, seconds: $0.value) }
                .sorted(by: IntegrationSetupTime.isSlower),
            failed: progress?.failed ?? [],
            finished: coreState == .running
        )
    }
}
