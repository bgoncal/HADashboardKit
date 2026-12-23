import HADashboardKit

/// One tab of a visual editor: the fields it asks for.
public struct DashboardConfigFormTab: Equatable, Identifiable, Sendable {
    public let kind: DashboardConfigFormTabKind
    public let fields: [HADashboardFormField]

    init(_ kind: DashboardConfigFormTabKind, _ schema: [HADashboardValue]) {
        self.kind = kind
        self.fields = schema.compactMap(HADashboardFormField.init)
    }

    init(_ kind: DashboardConfigFormTabKind, fields: [HADashboardFormField]) {
        self.kind = kind
        self.fields = fields
    }

    public var id: DashboardConfigFormTabKind {
        kind
    }
}
