import HADashboardRuntimeKit

/// What the fields of a form offer that the dashboard's context does not hold: the labels and the
/// integrations' entries, which a host reads from the server for the forms it shows.
public struct DashboardSelectorSources: Equatable, Sendable {
    public var labels: [ConfigLabel]
    public var configEntries: [ConfigEntry]

    public init(labels: [ConfigLabel] = [], configEntries: [ConfigEntry] = []) {
        self.labels = labels
        self.configEntries = configEntries
    }
}
