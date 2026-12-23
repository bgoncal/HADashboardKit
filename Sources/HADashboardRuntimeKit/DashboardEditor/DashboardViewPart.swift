/// What a view of sections has over and under them.
public enum DashboardViewPart: String, CaseIterable, Sendable {
    case header
    case footer

    /// The form of its settings.
    public var formKind: DashboardConfigFormKind {
        switch self {
        case .header: .viewHeader
        case .footer: .viewFooter
        }
    }
}
