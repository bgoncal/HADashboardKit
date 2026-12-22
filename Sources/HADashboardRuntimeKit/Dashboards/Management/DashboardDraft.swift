import Foundation

/// What the dashboard's dialog holds while it is filled in (`dialog-lovelace-dashboard-detail`):
/// the title, the icon, the address of a new dashboard, and who sees it where.
public struct DashboardDraft: Equatable, Sendable {
    public var title: String
    /// `mdi:view-dashboard`; empty for none.
    public var icon: String
    /// Only a new dashboard's address can be chosen.
    public var urlPath: String
    public var requiresAdmin: Bool
    public var showsInSidebar: Bool
    /// Whether the address was typed, after which the title no longer fills it in.
    public var hasEditedURLPath = false

    public init(
        title: String = "",
        icon: String = "",
        urlPath: String = "",
        requiresAdmin: Bool = false,
        showsInSidebar: Bool = true
    ) {
        self.title = title
        self.icon = icon
        self.urlPath = urlPath
        self.requiresAdmin = requiresAdmin
        self.showsInSidebar = showsInSidebar
    }

    /// The dialog's values for a dashboard that exists.
    public init(_ dashboard: ManagedDashboard) {
        self.init(
            title: dashboard.title ?? "",
            icon: dashboard.icon ?? "",
            urlPath: dashboard.urlPath,
            requiresAdmin: dashboard.requiresAdmin,
            showsInSidebar: dashboard.showsInSidebar
        )
    }

    /// A new dashboard's values, with what the kind of dashboard suggests (a map's title and
    /// icon), the address filled in from the title.
    public init(suggestedTitle: String?, suggestedIcon: String?, taken: Set<String>?) {
        self.init(title: suggestedTitle ?? "", icon: suggestedIcon ?? "")
        if let suggestedTitle, !suggestedTitle.isEmpty {
            urlPath = DashboardSlug.urlPath(forTitle: suggestedTitle, taken: taken)
        }
    }

    /// Types a title: until the address is typed, it follows the title.
    public mutating func setTitle(_ title: String, taken: Set<String>?) {
        self.title = title
        if !hasEditedURLPath, !title.isEmpty {
            urlPath = DashboardSlug.urlPath(forTitle: title, taken: taken)
        }
    }

    /// Types an address.
    public mutating func setURLPath(_ urlPath: String) {
        self.urlPath = urlPath
        hasEditedURLPath = true
    }

    public var isTitleValid: Bool {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    /// Whether the address is refused. An address that only followed the title is never checked,
    /// as in the frontend.
    public var isURLPathRefused: Bool {
        hasEditedURLPath && !DashboardSlug.isValidURLPath(urlPath)
    }

    /// The fields `lovelace/dashboards/update` is sent with.
    public var updateFields: [String: HADashboardValue] {
        var fields: [String: HADashboardValue] = [
            "require_admin": .bool(requiresAdmin),
            "show_in_sidebar": .bool(showsInSidebar),
            "title": .string(title),
        ]
        if !icon.isEmpty {
            fields["icon"] = .string(icon)
        }
        return fields
    }

    /// The fields `lovelace/dashboards/create` is sent with.
    public var createFields: [String: HADashboardValue] {
        updateFields.merging(["url_path": .string(urlPath), "mode": "storage"]) { _, new in new }
    }
}
