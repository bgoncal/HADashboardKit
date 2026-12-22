import Foundation

/// The blueprints the preview host answers with.
public enum DashboardBlueprintPreviewFixtures {
    /// `blueprint/list`.
    public static func list(domain: AutomationsItemDomain) -> HADashboardValue {
        [:]
    }

    /// `blueprint/import`.
    public static func imported(url: String) -> HADashboardValue? {
        nil
    }

    /// `blueprint/substitute`.
    public static func substituted(domain: AutomationsItemDomain, path: String, input: HADashboardValue)
        -> HADashboardValue? {
        nil
    }
}
