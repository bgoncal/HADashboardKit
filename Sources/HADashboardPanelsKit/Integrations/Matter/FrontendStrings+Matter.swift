import Foundation

/// The words the Matter pages look up by a value of a fixed vocabulary.
extension FrontendStrings {
    /// What the map calls each kind of node (`ui.panel.config.matter.visualization.<kind>`).
    static func category(_ category: MatterTopologyNodeCategory) -> String {
        switch category {
        case .borderRouter: uiPanelConfigMatterVisualizationBorderRouter
        case .router: uiPanelConfigMatterVisualizationRouter
        case .endDevice: uiPanelConfigMatterVisualizationEndDevice
        case .wifiAccessPoint: uiPanelConfigMatterVisualizationWifiAp
        case .offline: uiPanelConfigMatterVisualizationOffline
        case .unknown: uiPanelConfigMatterVisualizationUnknownDevices
        case .bridge: uiPanelConfigMatterVisualizationBridged
        }
    }
}
