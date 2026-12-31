import HADashboardKit
import HADashboardStrategiesKit

/// How a flow diagram puts the devices together on their way from the home, and where each of them is.
public struct EnergySankeyGrouping {
    public var byFloor: Bool
    public var byArea: Bool
    /// The area and the floor a device's entity is in.
    public var place: (_ entityId: String) -> (area: DashboardArea?, floor: DashboardFloor?)

    public init(
        byFloor: Bool = false,
        byArea: Bool = false,
        place: @escaping (String) -> (area: DashboardArea?, floor: DashboardFloor?) = { _ in (nil, nil) }
    ) {
        self.byFloor = byFloor
        self.byArea = byArea
        self.place = place
    }

    /// By where the registries say a device's entity is.
    public init(byFloor: Bool, byArea: Bool, hass: HomeAssistantSnapshot) {
        self.init(byFloor: byFloor, byArea: byArea) { entityId in
            let context = hass.context(of: entityId)
            return (context.area, context.floor)
        }
    }

    /// As a card is configured, both unless it says otherwise.
    public init(options: HADashboardEnergyCardOptions, hass: HomeAssistantSnapshot) {
        self.init(byFloor: options.groupsByFloor != false, byArea: options.groupsByArea != false, hass: hass)
    }
}
