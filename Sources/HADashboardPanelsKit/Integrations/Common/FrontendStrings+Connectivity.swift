/// The words of a page of the connectivity list.
extension FrontendStrings {
    /// `ui.panel.config.dashboard.<page>.main`
    static func pageTitle(_ page: ConnectivityPage) -> String {
        switch page {
        case .matter: uiPanelConfigDashboardMatterMain
        case .zha: uiPanelConfigDashboardZhaMain
        case .zwaveJS: uiPanelConfigDashboardZwaveJsMain
        case .knx: uiPanelConfigDashboardKnxMain
        case .lorawan: uiPanelConfigDashboardLorawanMain
        case .mqtt: uiPanelConfigDashboardMqttMain
        case .thread: uiPanelConfigDashboardThreadMain
        case .bluetooth: uiPanelConfigDashboardBluetoothMain
        case .serial: uiPanelConfigDashboardSerialMain
        case .modbus: uiPanelConfigDashboardModbusMain
        case .infrared: uiPanelConfigDashboardInfraredMain
        case .radioFrequency: uiPanelConfigDashboardRadioFrequencyMain
        case .insteon: uiPanelConfigDashboardInsteonMain
        case .tags: uiPanelConfigDashboardTagsMain
        }
    }

    /// `ui.panel.config.dashboard.<page>.secondary`
    static func pageDescription(_ page: ConnectivityPage) -> String {
        switch page {
        case .matter: uiPanelConfigDashboardMatterSecondary
        case .zha: uiPanelConfigDashboardZhaSecondary
        case .zwaveJS: uiPanelConfigDashboardZwaveJsSecondary
        case .knx: uiPanelConfigDashboardKnxSecondary
        case .lorawan: uiPanelConfigDashboardLorawanSecondary
        case .mqtt: uiPanelConfigDashboardMqttSecondary
        case .thread: uiPanelConfigDashboardThreadSecondary
        case .bluetooth: uiPanelConfigDashboardBluetoothSecondary
        case .serial: uiPanelConfigDashboardSerialSecondary
        case .modbus: uiPanelConfigDashboardModbusSecondary
        case .infrared: uiPanelConfigDashboardInfraredSecondary
        case .radioFrequency: uiPanelConfigDashboardRadioFrequencySecondary
        case .insteon: uiPanelConfigDashboardInsteonSecondary
        case .tags: uiPanelConfigDashboardTagsSecondary
        }
    }
}
