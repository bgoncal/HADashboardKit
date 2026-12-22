import Foundation

/// What changes of how a built-in panel is listed (`PanelMutableParams`): only what is set is
/// sent, and `null` puts a field back to what the server gives the panel.
public struct PanelUpdates: Equatable, Sendable {
    public var title: String??
    public var icon: String??
    public var requiresAdmin: Bool??
    public var showsInSidebar: Bool??

    public init(
        title: String?? = nil,
        icon: String?? = nil,
        requiresAdmin: Bool?? = nil,
        showsInSidebar: Bool?? = nil
    ) {
        self.title = title
        self.icon = icon
        self.requiresAdmin = requiresAdmin
        self.showsInSidebar = showsInSidebar
    }

    /// Everything back to what the server gives the panel (`_resetPanel`).
    public static let reset = PanelUpdates(
        title: .some(nil),
        icon: .some(nil),
        requiresAdmin: .some(nil),
        showsInSidebar: .some(nil)
    )

    /// What the panel's dialog saves (`_updatePanel`): only what differs from what it opened on.
    public init(from original: DashboardDraft, to edited: DashboardDraft) {
        self.init()
        if edited.title != original.title {
            title = .some(edited.title)
        }
        if edited.icon != original.icon {
            icon = .some(edited.icon.isEmpty ? nil : edited.icon)
        }
        if edited.requiresAdmin != original.requiresAdmin {
            requiresAdmin = .some(edited.requiresAdmin)
        }
        if edited.showsInSidebar != original.showsInSidebar {
            showsInSidebar = .some(edited.showsInSidebar)
        }
    }

    public var isEmpty: Bool {
        fields.isEmpty
    }

    /// The fields `frontend/update_panel` is sent with, besides the panel's address.
    public var fields: [String: HADashboardValue] {
        var fields: [String: HADashboardValue] = [:]
        if let title {
            fields["title"] = title.map(HADashboardValue.string) ?? .null
        }
        if let icon {
            fields["icon"] = icon.map(HADashboardValue.string) ?? .null
        }
        if let requiresAdmin {
            fields["require_admin"] = requiresAdmin.map(HADashboardValue.bool) ?? .null
        }
        if let showsInSidebar {
            fields["show_in_sidebar"] = showsInSidebar.map(HADashboardValue.bool) ?? .null
        }
        return fields
    }
}
