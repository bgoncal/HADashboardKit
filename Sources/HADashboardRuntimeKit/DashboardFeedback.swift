/// What a tap on a dashboard is felt as, where the device can make it felt.
public enum DashboardFeedback: String, CaseIterable, Sendable {
    /// An action was carried out.
    case tap
    /// An action is asked about before it runs.
    case warning
    /// A tap that can do nothing now: what was tapped is not the home as it is, while its server
    /// is awaited.
    case failure
}
