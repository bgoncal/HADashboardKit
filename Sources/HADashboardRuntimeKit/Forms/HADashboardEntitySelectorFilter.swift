import Foundation

/// Which entities a selector offers: of some domains, device classes, an integration, with some
/// features or units, on some devices. The frontend's `EntitySelectorFilter`.
public struct HADashboardEntitySelectorFilter: Equatable, Sendable {
    public let integration: String?
    public let domains: [String]
    public let deviceClasses: [String]
    /// Each a set of feature bits the entity has to support, any of them.
    public let supportedFeatures: [Int]
    public let units: [String]
    public let device: HADashboardDeviceSelectorFilter?

    public init(
        integration: String? = nil,
        domains: [String] = [],
        deviceClasses: [String] = [],
        supportedFeatures: [Int] = [],
        units: [String] = [],
        device: HADashboardDeviceSelectorFilter? = nil
    ) {
        self.integration = integration
        self.domains = domains
        self.deviceClasses = deviceClasses
        self.supportedFeatures = supportedFeatures
        self.units = units
        self.device = device
    }

    init(_ value: HADashboardValue) {
        self.init(
            integration: value["integration"]?.stringValue,
            domains: value.oneOrMany("domain").compactMap(\.stringValue),
            deviceClasses: value.oneOrMany("device_class").compactMap(\.stringValue),
            supportedFeatures: value.oneOrMany("supported_features").compactMap(\.intValue),
            units: value.oneOrMany("unit_of_measurement").compactMap(\.stringValue),
            device: value["device"].map(HADashboardDeviceSelectorFilter.init)
        )
    }

    /// Whether an entity is one the filter lets through: the frontend's `filterSelectorEntities`
    /// for one filter. What is not known of the entity (its integration) is not held against it.
    public func matches(
        entityId: String,
        deviceClass: String?,
        integration: String?,
        supportedFeatures: Int,
        unit: String?
    ) -> Bool {
        let domain = String(entityId.prefix { $0 != "." })
        if !domains.isEmpty, !domains.contains(domain) {
            return false
        }
        if !deviceClasses.isEmpty, !deviceClasses.contains(deviceClass ?? "") {
            return false
        }
        if let wanted = self.integration, let integration, wanted != integration {
            return false
        }
        if !self.supportedFeatures.isEmpty,
           !self.supportedFeatures.contains(where: { supportedFeatures & $0 == $0 }) {
            return false
        }
        if !units.isEmpty, !units.contains(unit ?? "") {
            return false
        }
        return true
    }
}
