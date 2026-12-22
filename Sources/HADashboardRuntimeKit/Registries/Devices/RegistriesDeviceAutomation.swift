import Foundation

/// A trigger, a condition or an action a device offers automations (`DeviceAutomation` of
/// `device_automation/<kind>/list`).
public struct RegistriesDeviceAutomation: Identifiable, Equatable, Sendable {
    public let deviceId: String
    /// The integration that offers it, whose words name it.
    public let domain: String
    /// The entity it is about, by its id or by its registry id.
    public let entityId: String?
    public let type: String?
    public let subtype: String?
    /// `metadata.secondary`: one the lists show after the others.
    public let isSecondary: Bool
    /// What the server answered, which an automation is written with.
    public let raw: HADashboardValue

    public var id: String {
        [domain, type ?? "", subtype ?? "", entityId ?? ""].joined(separator: "|")
    }

    public init(
        deviceId: String,
        domain: String,
        entityId: String? = nil,
        type: String? = nil,
        subtype: String? = nil,
        isSecondary: Bool = false,
        raw: HADashboardValue = .null
    ) {
        self.deviceId = deviceId
        self.domain = domain
        self.entityId = entityId
        self.type = type
        self.subtype = subtype
        self.isSecondary = isSecondary
        self.raw = raw
    }

    public init?(value: HADashboardValue) {
        guard let deviceId = value["device_id"]?.stringValue, let domain = value["domain"]?.stringValue else {
            return nil
        }
        self.init(
            deviceId: deviceId,
            domain: domain,
            entityId: value["entity_id"]?.stringValue,
            type: value["type"]?.stringValue,
            subtype: value["subtype"]?.stringValue,
            isSecondary: value["metadata"]?["secondary"]?.boolValue ?? false,
            raw: value
        )
    }

    /// Reads the reply to `device_automation/<kind>/list`, the secondary ones after the others, each
    /// group in the server's order (`sortDeviceAutomations`).
    public static func list(from value: HADashboardValue) -> [RegistriesDeviceAutomation] {
        let automations = (value.arrayValue ?? []).compactMap(RegistriesDeviceAutomation.init(value:))
        return automations.filter { !$0.isSecondary } + automations.filter(\.isSecondary)
    }

    /// The integrations whose words the automations are named with, each once, sorted.
    public static func domains(of automations: [RegistriesDeviceAutomation]) -> [String] {
        Set(automations.map(\.domain)).sorted()
    }

    /// What the automation is called (`localizeDeviceAutomationTrigger` and its like): the
    /// integration's words for its type, with the entity's name and its subtype in them, else its
    /// subtype in quotes and its type as the server names them.
    ///
    /// - Parameters:
    ///   - translations: The server's `device_automation` words of the integration.
    ///   - entityName: What the entity it is about is called (`getEntityName`).
    public func name(
        kind: RegistriesDeviceAutomationKind,
        translations: [String: String],
        entityName: String
    ) -> String {
        let prefix = "component.\(domain).device_automation.\(kind.rawValue)"
        let subtypeName = subtype.map { translations["\(prefix)_subtype.\($0)"] ?? $0 } ?? ""
        if let type, let template = translations["\(prefix)_type.\(type)"], !template.isEmpty {
            return template
                .replacingOccurrences(of: "{entity_name}", with: entityName)
                .replacingOccurrences(of: "{subtype}", with: subtypeName)
        }
        if let subtype {
            return "\"\(subtype)\" \(type ?? "")".trimmingCharacters(in: .whitespaces)
        }
        return type ?? ""
    }

    /// The entity ids of the registry's entries by their registry ids, read from the reply to
    /// `config/entity_registry/list`: the server names an automation's entity by its registry id.
    public static func entityIdsByRegistryId(from value: HADashboardValue) -> [String: String] {
        var ids: [String: String] = [:]
        for entry in value.arrayValue ?? [] {
            if let id = entry["id"]?.stringValue, let entityId = entry["entity_id"]?.stringValue {
                ids[id] = entityId
            }
        }
        return ids
    }

    /// What the entity an automation is about is called (`getEntityName`): an entity id's name as
    /// the home says it, a registry id's through the registry, else "<unknown entity>".
    ///
    /// - Parameters:
    ///   - entityIdsByRegistryId: The registry's entity ids by their registry ids.
    ///   - name: What an entity is called, `nil` when the home does not know it.
    public func entityName(
        entityIdsByRegistryId: [String: String],
        unknown: String,
        name: (_ entityId: String) -> String?
    ) -> String {
        guard let entityId, !entityId.isEmpty else {
            return "<\(unknown)>"
        }
        if entityId.contains(".") {
            return name(entityId) ?? entityId
        }
        guard let resolved = entityIdsByRegistryId[entityId] else {
            return "<\(unknown)>"
        }
        return name(resolved) ?? entityId
    }
}
