import Foundation

/// What a device can be added to from its page (`ha-device-add-to-dialog`): a new automation, as
/// its trigger, condition or action, a new script, as its action, or a new scene of its entities.
/// The frontend's dialog also adds the device to a dashboard, which the dashboard editor does. An
/// area's page offers the same of the area (`dialog-area-add-to`).
public enum RegistriesDeviceAddTo: String, CaseIterable, Sendable {
    case automationTrigger = "automation_trigger"
    case automationCondition = "automation_condition"
    case automationAction = "automation_action"
    case scriptAction = "script_action"
    case scene

    /// What the device offers automations that the option adds, `nil` for a scene.
    public var automationKind: RegistriesDeviceAutomationKind? {
        switch self {
        case .automationTrigger: .trigger
        case .automationCondition: .condition
        case .automationAction, .scriptAction: .action
        case .scene: nil
        }
    }

    /// The icon the frontend's dialog gives the option.
    public var icon: MaterialDesignIcons {
        switch self {
        case .automationTrigger: .robotOutlineIcon
        case .automationCondition: .playlistCheckIcon
        case .automationAction: .playCircleOutlineIcon
        case .scriptAction: .scriptTextOutlineIcon
        case .scene: .paletteIcon
        }
    }

    /// The page that starts a new automation, script or scene with the device in it: the
    /// frontend's `addToActionHandler` and `showSceneEditor`. A scene's entities are handed over in
    /// the frontend's memory, not in its address.
    public func path(forDeviceId deviceId: String) -> String {
        path(target: URLQueryItem(name: "target_device_id", value: deviceId))
    }

    /// The page that starts a new automation, script or scene with the area in it.
    public func path(forAreaId areaId: String) -> String {
        path(target: URLQueryItem(name: "target_area_id", value: areaId))
    }

    private func path(target: URLQueryItem) -> String {
        guard let automationKind else {
            return "/config/scene/edit/new"
        }
        var components = URLComponents()
        components.path = "/config/\(self == .scriptAction ? "script" : "automation")/edit/new"
        components.queryItems = [
            URLQueryItem(name: "add_automation_element", value: automationKind.rawValue),
            target,
        ]
        return components.string ?? components.path
    }

    /// The options the dialog offers, in its order: a scene only when the server has scenes and
    /// the device has entities one would keep.
    public static func options(canCreateScene: Bool) -> [RegistriesDeviceAddTo] {
        allCases.filter { $0 != .scene || canCreateScene }
    }

    /// The device's entities a new scene would keep (`filterAddToSceneEntityIds`): those that are
    /// neither configuration nor diagnostic, not hidden, of a domain scenes keep, and have a state.
    public static func sceneEntityIds(of entities: [ConfigEntity], hasState: (String) -> Bool) -> [String] {
        entities
            .filter { entity in
                entity.entityCategory == nil && !entity.isHidden
                    && RegistriesSceneIgnoredDomain(rawValue: entity.domain) == nil && hasState(entity.entityId)
            }
            .map(\.entityId)
    }
}
