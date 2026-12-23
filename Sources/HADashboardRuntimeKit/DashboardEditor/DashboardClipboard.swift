import Combine
import HADashboardKit

/// What was copied or cut on any dashboard, one of each kind, for as long as the app runs
/// (`dashboardCardClipboard`, `dashboardBadgeClipboard` and `dashboardSectionClipboard`, which the
/// frontend keeps for the session).
@MainActor
public final class DashboardClipboard: ObservableObject {
    /// The one every dashboard's editor shares.
    public static let shared = DashboardClipboard()

    @Published public private(set) var card: HADashboardValue?
    @Published public private(set) var badge: HADashboardValue?
    @Published public private(set) var section: HADashboardValue?

    public init() {}

    public subscript(kind: DashboardItemKind) -> HADashboardValue? {
        switch kind {
        case .card: card
        case .badge: badge
        case .section: section
        case .view: nil
        }
    }

    /// Views are not copied, as in the frontend.
    public func copy(_ value: HADashboardValue, kind: DashboardItemKind) {
        switch kind {
        case .card: card = value
        case .badge: badge = value
        case .section: section = value
        case .view: break
        }
    }
}
