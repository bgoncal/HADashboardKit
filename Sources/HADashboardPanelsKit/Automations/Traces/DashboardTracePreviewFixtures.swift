import Foundation

/// The traces the preview host answers with.
public enum DashboardTracePreviewFixtures {
    /// `trace/list`.
    public static func list(domain: AutomationsItemDomain, itemId: String) -> HADashboardValue {
        []
    }

    /// `trace/get`.
    public static func trace(domain: AutomationsItemDomain, itemId: String, runId: String) -> HADashboardValue? {
        nil
    }

    /// `trace/contexts`.
    public static let contexts: HADashboardValue = [:]
}
