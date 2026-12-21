import Foundation

/// The integrations page of Home Assistant's settings (`ha-config-integrations-dashboard`): an
/// integration a card, by name, with the ignored and the disabled entries apart.
public struct IntegrationsOverview: Equatable, Sendable {
    /// The integrations set up, by name.
    public let configured: [IntegrationCard]
    /// The integrations whose discovery the user ignored.
    public let ignored: [IntegrationCard]
    /// The integrations whose entries are all disabled.
    public let disabled: [IntegrationCard]

    /// - Parameter integrationName: an integration's name, by its domain.
    public init(registries: ConfigRegistries, integrationName: (String) -> String) {
        func cards(_ entries: [ConfigEntry]) -> [IntegrationCard] {
            Dictionary(grouping: entries, by: \.domain)
                .map { domain, entries in
                    IntegrationCard(
                        domain: domain,
                        name: integrationName(domain),
                        entries: entries,
                        registries: registries
                    )
                }
                .sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
        }
        let entries = registries.configEntries
        self.configured = cards(entries.filter { !$0.isIgnored && !$0.isDisabled })
        self.ignored = cards(entries.filter(\.isIgnored))
        self.disabled = cards(entries.filter { !$0.isIgnored && $0.isDisabled })
    }
}
