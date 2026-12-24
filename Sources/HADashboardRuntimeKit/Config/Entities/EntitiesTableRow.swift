import Foundation

/// An entity as the entities table lists it (`ha-config-entities`' rows).
public struct EntitiesTableRow: Identifiable, Equatable, Sendable {
    public var id: String {
        entityId
    }

    public let entityId: String
    public let name: String
    public let deviceName: String?
    public let areaName: String?
    /// The device's name with its area when another device has the same one, which tells their
    /// groups apart.
    public let deviceFullName: String?
    /// What kind of entity it is, by name.
    public let domainName: String
    /// The integration that provides it, by name.
    public let integrationName: String
    public let isDisabled: Bool
    public let isHidden: Bool
    /// It has a state, which says it is unavailable.
    public let isUnavailable: Bool
    /// Its integration no longer provides it: its state was restored from the last run.
    public let isRestored: Bool
    /// It has no entry in the registry, so nothing about it can be changed here.
    public let isReadOnly: Bool
    /// It has a state that is not unavailable.
    public let isAvailable: Bool

    public init(
        entityId: String,
        name: String,
        deviceName: String? = nil,
        areaName: String? = nil,
        deviceFullName: String? = nil,
        domainName: String = "",
        integrationName: String,
        isDisabled: Bool = false,
        isHidden: Bool = false,
        isUnavailable: Bool = false,
        isRestored: Bool = false,
        isReadOnly: Bool = false,
        isAvailable: Bool = true
    ) {
        self.entityId = entityId
        self.name = name
        self.deviceName = deviceName
        self.areaName = areaName
        self.deviceFullName = deviceFullName ?? deviceName
        self.domainName = domainName
        self.integrationName = integrationName
        self.isDisabled = isDisabled
        self.isHidden = isHidden
        self.isUnavailable = isUnavailable
        self.isRestored = isRestored
        self.isReadOnly = isReadOnly
        self.isAvailable = isAvailable
    }

    /// Whether the status filter lets it through: any chosen status of it, or no status chosen.
    public func passes(_ filter: Set<EntityStatusFilter>) -> Bool {
        guard !filter.isEmpty else {
            return true
        }
        return filter.contains { status in
            switch status {
            case .available: isAvailable
            case .unavailable: isUnavailable
            case .enabled: !isDisabled
            case .disabled: isDisabled
            case .visible: !isHidden
            case .hidden: isHidden
            case .readOnly: isReadOnly
            case .restored: isRestored
            }
        }
    }

    /// Whether a search finds it, by any of the columns the table filters on.
    public func matches(_ query: String) -> Bool {
        let query = query.trimmingCharacters(in: .whitespaces)
        guard !query.isEmpty else {
            return true
        }
        return [name, entityId, deviceName, areaName, integrationName].compactMap { $0 }
            .contains { $0.localizedStandardContains(query) }
    }

    /// The status the table's column says, the most telling first; `nil` for an available entity.
    public var status: EntityStatusFilter? {
        if isRestored {
            return .restored
        }
        if isUnavailable {
            return .unavailable
        }
        if isDisabled {
            return .disabled
        }
        if isHidden {
            return .hidden
        }
        if isReadOnly {
            return .readOnly
        }
        return nil
    }
}
