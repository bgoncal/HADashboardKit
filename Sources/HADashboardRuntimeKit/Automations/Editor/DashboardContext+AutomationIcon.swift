import Foundation

public extension DashboardContext {
    /// The icon a row leads with: the type's, or for an action and an integration's own trigger or
    /// condition the one the server names, else its integration's (`ha-service-icon`,
    /// `ha-trigger-icon`, `ha-condition-icon`).
    func automationIcon(_ element: AutomationElement) -> MaterialDesignIcons? {
        switch element.kind {
        case .trigger:
            element.triggerType.icon ?? serverIcon(.triggers, id: element.typeKey) ?? .bookmarkIcon
        case .condition:
            element.conditionType.icon ?? serverIcon(.conditions, id: element.typeKey) ?? .bookmarkIcon
        case .action:
            (element.actionType == .service ? element.value["action"]?.stringValue : nil)
                .flatMap { serverIcon(.services, id: $0) } ?? element.actionType.icon
        case .unknown:
            nil
        }
    }

    private func serverIcon(_ category: AutomationIconCategory, id: String) -> MaterialDesignIcons? {
        let domain = id.split(separator: ".").first.flatMap { Domain(rawValue: String($0)) }
        let fallback = domain.map(describer.domainIcon)
        return automationWords.iconName(category, id: id)
            .map { MaterialDesignIcons(serversideValueNamed: $0, fallback: fallback ?? .bookmarkIcon) } ?? fallback
    }
}
