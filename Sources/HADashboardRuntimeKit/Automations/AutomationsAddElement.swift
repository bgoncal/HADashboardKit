import Foundation

/// What a new automation or script starts with when its editor is opened from an entity's, a
/// device's or an area's page: the frontend's `add_automation_element` query with one of
/// `target_entity_id`, `target_device_id` and `target_area_id`.
public struct AutomationsAddElement: Equatable, Sendable {
    /// The kind of element whose list is opened.
    public var kind: AutomationElementKind
    public var entityId: String?
    public var deviceId: String?
    public var areaId: String?

    public init(kind: AutomationElementKind, entityId: String? = nil, deviceId: String? = nil, areaId: String? = nil) {
        self.kind = kind
        self.entityId = entityId
        self.deviceId = deviceId
        self.areaId = areaId
    }

    /// The target the element starts with, as an action's `target` is written: the entity when
    /// there is one, else the device, else the area, as the frontend picks
    /// (`getAddAutomationElementTargetFromQuery`). `nil` when none is named.
    public var target: HADashboardValue? {
        if let entityId {
            return ["entity_id": .string(entityId)]
        }
        if let deviceId {
            return ["device_id": .string(deviceId)]
        }
        if let areaId {
            return ["area_id": .string(areaId)]
        }
        return nil
    }

    init?(queryItems: [URLQueryItem]) {
        func value(_ name: String) -> String? {
            queryItems.first { $0.name == name }?.value.flatMap { $0.isEmpty ? nil : $0 }
        }
        guard let kind = value("add_automation_element").flatMap(AutomationElementKind.init(rawValue:)),
              kind != .unknown else {
            return nil
        }
        self.init(
            kind: kind,
            entityId: value("target_entity_id"),
            deviceId: value("target_device_id"),
            areaId: value("target_area_id")
        )
    }

    var queryItems: [URLQueryItem] {
        [
            URLQueryItem(name: "add_automation_element", value: kind.rawValue),
            entityId.map { URLQueryItem(name: "target_entity_id", value: $0) },
            deviceId.map { URLQueryItem(name: "target_device_id", value: $0) },
            areaId.map { URLQueryItem(name: "target_area_id", value: $0) },
        ].compactMap { $0 }
    }
}
