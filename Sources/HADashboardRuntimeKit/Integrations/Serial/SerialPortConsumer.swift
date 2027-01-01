import Foundation

/// An integration's entry or an app that uses a serial port (`SerialPortConsumer`).
public struct SerialPortConsumer: Equatable, Sendable {
    public var kind: SerialPortConsumerKind
    public var title: String?
    /// Whether it is running, and so holds the port now.
    public var isActive: Bool
    /// The entry's integration.
    public var domain: String?
    public var configEntryId: String?
    /// The app's slug.
    public var slug: String?

    public init(
        kind: SerialPortConsumerKind,
        title: String? = nil,
        isActive: Bool = true,
        domain: String? = nil,
        configEntryId: String? = nil,
        slug: String? = nil
    ) {
        self.kind = kind
        self.title = title
        self.isActive = isActive
        self.domain = domain
        self.configEntryId = configEntryId
        self.slug = slug
    }

    public init(value: HADashboardValue) {
        self.init(
            kind: SerialPortConsumerKind(name: value["kind"]?.stringValue),
            title: value["title"]?.stringValue,
            isActive: value["active"]?.boolValue ?? false,
            domain: value["domain"]?.stringValue,
            configEntryId: value["config_entry_id"]?.stringValue,
            slug: value["slug"]?.stringValue
        )
    }

    /// The integration whose panel the consumer is configured in: the entry's own, or the one that
    /// stands for the app.
    public var panelDomain: String? {
        switch kind {
        case .configEntry: domain
        case .app: slug.flatMap(SerialAppIntegration.init(rawValue:))?.domain
        case .unknown: nil
        }
    }

    /// What it is called: its title, or else its integration's name or its slug.
    public func name(integrationName: (String) -> String) -> String {
        if let title, !title.isEmpty {
            return title
        }
        if let domain, !domain.isEmpty {
            return integrationName(domain)
        }
        return slug ?? ""
    }

    /// Where its row leads: the panel of its integration while it runs and the server has the
    /// integration loaded, or else the entry's or the app's own page. `nil` for one that has
    /// neither.
    ///
    /// - Parameter components: the integrations the server has loaded.
    public func address(components: Set<String>) -> String? {
        let panelDomain = isActive ? panelDomain.flatMap { components.contains($0) ? $0 : nil } : nil
        switch kind {
        case .configEntry:
            guard let domain, let configEntryId else {
                return nil
            }
            if let panelDomain,
               let panel = IntegrationConfigPanel.address(forDomain: panelDomain, entryId: configEntryId) {
                return panel
            }
            return "/config/integrations/integration/\(domain)#config_entry=\(configEntryId)"
        case .app:
            if let panelDomain, let panel = IntegrationConfigPanel.address(forDomain: panelDomain) {
                return panel
            }
            return slug.map { IntegrationAddress.config("app", $0, "info") }
        case .unknown:
            return nil
        }
    }
}
