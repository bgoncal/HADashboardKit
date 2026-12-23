import HADashboardKit

/// Where a dashboard being edited is read from and written to: the server, behind whatever carries
/// the messages to it.
@MainActor
public protocol DashboardEditStore: AnyObject {
    /// The configuration as the server keeps it, with the keys whose value is null.
    func read() async throws -> HADashboardValue
    /// Writes the whole configuration in the place of the one the server keeps.
    func save(_ configuration: HADashboardValue) async throws
    /// Forgets the configuration, so that the dashboard is as one nobody edited.
    func delete() async throws
}
