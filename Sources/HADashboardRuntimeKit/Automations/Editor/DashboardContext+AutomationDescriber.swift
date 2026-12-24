import Foundation

public extension DashboardContext {
    /// What describes a trigger, a condition or an action in a row, with everything the home
    /// knows: the entities' names, the server's words for actions and integrations' triggers and
    /// conditions, and the names of the devices, areas and floors an action acts on.
    func automationDescriber(_ strings: AutomationsElementStrings) -> AutomationElementDescriber {
        let hass = hass
        let presenter = presenter
        return AutomationElementDescriber(
            strings: strings,
            words: automationWords,
            entityName: entityName,
            domainName: presenter.integrationName,
            targetName: { kind, id in
                switch kind {
                case .device: hass.devices[id]?.displayName
                case .area: hass.area(id)?.name
                case .floor: hass.floor(id)?.name
                case .entity, .label, .unknown: nil
                }
            },
            timeText: presenter.clockText
        )
    }
}
