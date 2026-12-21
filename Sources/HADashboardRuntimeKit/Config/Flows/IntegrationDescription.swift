import Foundation

/// An integration, or a brand that groups several, as `integration/descriptions` describes it: what
/// it is called and how it is set up. The frontend's `Integration` and `Brand`.
public struct IntegrationDescription: Identifiable, Equatable, Sendable {
    public var id: String {
        domain
    }

    public let domain: String
    public let name: String
    /// Whether it is set up with a flow in the interface rather than in YAML.
    public let hasConfigFlow: Bool
    public let type: IntegrationType?
    /// The integration that sets this one up, for one that is supported by another.
    public let supportedBy: String?
    /// A brand's integrations.
    public let integrations: [IntegrationDescription]
    /// Standards its devices speak (`zwave`, `zigbee`, `matter`…), which are added through them.
    public let iotStandards: [String]
    public let isSingleConfigEntry: Bool
    /// Whether it is a custom integration rather than one of Home Assistant's own.
    public let isCustom: Bool

    public init(
        domain: String,
        name: String,
        hasConfigFlow: Bool = false,
        type: IntegrationType? = nil,
        supportedBy: String? = nil,
        integrations: [IntegrationDescription] = [],
        iotStandards: [String] = [],
        isSingleConfigEntry: Bool = false,
        isCustom: Bool = false
    ) {
        self.domain = domain
        self.name = name
        self.hasConfigFlow = hasConfigFlow
        self.type = type
        self.supportedBy = supportedBy
        self.integrations = integrations
        self.iotStandards = iotStandards
        self.isSingleConfigEntry = isSingleConfigEntry
        self.isCustom = isCustom
    }

    init(domain: String, value: HADashboardValue, name: String?, isCustom: Bool) {
        let children = (value["integrations"]?.objectValue ?? [:])
            .map { IntegrationDescription(domain: $0.key, value: $0.value, name: nil, isCustom: isCustom) }
            .sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
        self.init(
            domain: domain,
            name: name ?? value["name"]?.stringValue ?? domain,
            hasConfigFlow: value.flag("config_flow"),
            type: value["integration_type"]?.stringValue.map { IntegrationType(rawValue: $0) ?? .unknown },
            supportedBy: value["supported_by"]?.stringValue,
            integrations: children,
            iotStandards: value["iot_standards"]?.stringArrayValue ?? [],
            isSingleConfigEntry: value.flag("single_config_entry"),
            isCustom: isCustom
        )
    }

    /// Whether it is a brand grouping several integrations rather than one.
    public var isBrand: Bool {
        !integrations.isEmpty
    }

    /// Whether a search finds it: in its name or its domain, or in one of its integrations'.
    public func matches(_ query: String) -> Bool {
        let trimmed = query.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else {
            return true
        }
        return [name, domain]
            .contains { $0.range(of: trimmed, options: [.caseInsensitive, .diacriticInsensitive]) != nil }
            || integrations.contains { $0.matches(trimmed) }
    }
}
