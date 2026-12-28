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
    /// Whether it is a custom one in the place of Home Assistant's own (`overwrites_built_in`).
    public let replacesBuiltIn: Bool
    /// Whether it needs the internet (an `iot_class` of the cloud).
    public let isCloud: Bool

    public init(
        domain: String,
        name: String,
        hasConfigFlow: Bool = false,
        type: IntegrationType? = nil,
        supportedBy: String? = nil,
        integrations: [IntegrationDescription] = [],
        iotStandards: [String] = [],
        isSingleConfigEntry: Bool = false,
        isCustom: Bool = false,
        replacesBuiltIn: Bool = false,
        isCloud: Bool = false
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
        self.replacesBuiltIn = replacesBuiltIn
        self.isCloud = isCloud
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
            isCustom: isCustom,
            replacesBuiltIn: value.flag("overwrites_built_in"),
            isCloud: value["iot_class"]?.stringValue?.hasPrefix("cloud_") ?? false
        )
    }

    /// Whether it is a brand rather than an integration: it groups several, or its devices are
    /// added through a standard.
    public var isBrand: Bool {
        type == nil && (!integrations.isEmpty || !iotStandards.isEmpty)
    }

    /// Whether the list shows it without a search. An integration set up in YAML is only found by
    /// searching, and hardware sets itself up.
    public var isListed: Bool {
        type != .hardware && (hasConfigFlow || !iotStandards.isEmpty || supportedBy != nil)
    }

    /// The rows of its page, in the frontend's order: the standards its devices speak, a brand's
    /// integrations with those that have a flow first, and for an integration its own set-up.
    public var pageRows: [IntegrationPageRow] {
        var rows = iotStandards
            .map(IntegrationProtocol.init(standard:))
            .filter { $0 != .unknown }
            .map(IntegrationPageRow.addDevice)
        let children = integrations.filter { $0.type != .hardware }
        rows += children.filter(\.hasConfigFlow).map(IntegrationPageRow.integration)
        rows += children.filter { !$0.hasConfigFlow }.map(IntegrationPageRow.integration)
        let own = IntegrationProtocol(domain: domain)
        if own != .unknown, !rows.contains(.addDevice(own)) {
            rows.append(.addDevice(own))
        }
        if hasConfigFlow {
            rows.append(.setUp(self))
        }
        return rows
    }

    /// The integrations whose discovered devices its page shows.
    public var flowDomains: Set<String> {
        guard !integrations.isEmpty else {
            return [domain]
        }
        // HomeKit devices are not Apple's, though Apple's brand lists the integration.
        return Set(integrations.map(\.domain)).subtracting(domain == "apple" ? ["homekit_controller"] : [])
    }

    /// The same with its integrations taken from `others` where a custom one is among them.
    func replacingIntegrations(with others: [String: IntegrationDescription]) -> IntegrationDescription {
        guard integrations.contains(where: { others[$0.domain]?.isCustom == true }) else {
            return self
        }
        return IntegrationDescription(
            domain: domain,
            name: name,
            hasConfigFlow: hasConfigFlow,
            type: type,
            supportedBy: supportedBy,
            integrations: integrations
                .map { child in others[child.domain].flatMap { $0.isCustom ? $0 : nil } ?? child }
                .sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending },
            iotStandards: iotStandards,
            isSingleConfigEntry: isSingleConfigEntry,
            isCustom: isCustom,
            replacesBuiltIn: replacesBuiltIn,
            isCloud: isCloud
        )
    }

    /// Whether its name or its domain starts with the query.
    func starts(with query: String) -> Bool {
        [name, domain].contains {
            $0.range(of: query, options: [.caseInsensitive, .diacriticInsensitive, .anchored]) != nil
        }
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
