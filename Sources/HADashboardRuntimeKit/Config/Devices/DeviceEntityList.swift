import Foundation

/// The entities of one card of a device's page (`ha-device-entities-card`), under the names the
/// card gives them and in its order: the enabled ones, those named after the device itself before
/// the ones with a name of their own, and the disabled ones apart.
public struct DeviceEntityList: Equatable, Sendable {
    public struct Item: Identifiable, Equatable, Sendable {
        public var id: String {
            entity.id
        }

        public let entity: ConfigEntity
        /// The entity's own name, the device's for one that has none.
        public let name: String
    }

    public let enabled: [Item]
    public let disabled: [Item]

    /// - Parameter deviceName: what the device is called.
    public init(entities: [ConfigEntity], deviceName: String) {
        let named = entities.map { (entity: $0, ownName: $0.ownName(deviceName: deviceName)) }.sorted {
            ($0.ownName ?? deviceName).localizedStandardCompare($1.ownName ?? deviceName) == .orderedAscending
        }
        func items(_ isIncluded: (ConfigEntity, String?) -> Bool) -> [Item] {
            named.filter { isIncluded($0.entity, $0.ownName) }.map {
                Item(entity: $0.entity, name: $0.ownName ?? deviceName)
            }
        }
        enabled = items { $0.disabledBy == nil && $1 == nil } + items { $0.disabledBy == nil && $1 != nil }
        disabled = items { entity, _ in entity.disabledBy != nil }
    }
}
