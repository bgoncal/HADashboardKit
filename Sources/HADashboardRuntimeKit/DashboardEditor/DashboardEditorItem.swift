import HADashboardKit

/// A card, a badge or a section whose configuration is being written: one of the dashboard's, or one
/// to be added to it.
public struct DashboardEditorItem: Equatable, Identifiable, Sendable {
    public let kind: DashboardItemKind
    /// Where it is, or where it goes: a list for one that is added to its end, the place itself for a
    /// header's or a footer's card.
    public let path: DashboardConfigPath
    public let isNew: Bool
    /// Its configuration as it is, `nil` for a new one.
    public let value: HADashboardValue?

    public init(kind: DashboardItemKind, path: DashboardConfigPath, isNew: Bool, value: HADashboardValue? = nil) {
        self.kind = kind
        self.path = path
        self.isNew = isNew
        self.value = value
    }

    public var id: String {
        path.description
    }
}
