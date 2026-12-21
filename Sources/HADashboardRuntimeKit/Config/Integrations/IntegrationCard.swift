import Foundation

/// An integration as the integrations page shows it (`ha-integration-card`): its entries, the
/// state the most pressing of them is in, and what its card counts.
public struct IntegrationCard: Identifiable, Equatable, Sendable {
    public var id: String {
        domain
    }

    public let domain: String
    public let name: String
    public let entries: [ConfigEntry]
    public let state: ConfigEntryState
    public let summary: IntegrationCardSummary?

    public init(domain: String, name: String, entries: [ConfigEntry], registries: ConfigRegistries) {
        self.domain = domain
        self.name = name
        self.entries = entries
        self.state = IntegrationCardSummary.state(of: entries)
        let entryIds = Set(entries.map(\.entryId))
        let devices = registries.devices.filter { device in device.configEntries.contains(where: entryIds.contains) }
        let entityCount = devices.isEmpty
            ? registries.entities.filter { $0.configEntryId.map(entryIds.contains) ?? false }.count
            : 0
        self.summary = IntegrationCardSummary(entries: entries, devices: devices, entityCount: entityCount)
    }

    /// Whether a search finds it: by its name, its domain or one of its entries' titles.
    public func matches(_ query: String) -> Bool {
        let query = query.trimmingCharacters(in: .whitespaces)
        guard !query.isEmpty else {
            return true
        }
        return ([name, domain] + entries.map(\.title)).contains { $0.localizedStandardContains(query) }
    }
}
