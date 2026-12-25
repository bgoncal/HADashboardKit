import Foundation

/// The words the Zigbee pages look up by a value of a fixed vocabulary.
extension FrontendStrings {
    /// `ui.panel.config.integrations.config_entry.state.<state>`
    static func entryState(_ state: ConfigEntryState) -> String {
        switch state {
        case .loaded: uiPanelConfigIntegrationsConfigEntryStateLoaded
        case .setupError: uiPanelConfigIntegrationsConfigEntryStateSetupError
        case .migrationError: uiPanelConfigIntegrationsConfigEntryStateMigrationError
        case .setupRetry: uiPanelConfigIntegrationsConfigEntryStateSetupRetry
        case .notLoaded: uiPanelConfigIntegrationsConfigEntryStateNotLoaded
        case .failedUnload: uiPanelConfigIntegrationsConfigEntryStateFailedUnload
        case .setupInProgress: uiPanelConfigIntegrationsConfigEntryStateSetupInProgress
        case .unloadInProgress: uiPanelConfigIntegrationsConfigEntryStateUnloadInProgress
        case .unknown: uiDialogsZhaDeviceInfoUnknown
        }
    }

    /// `computeZHADeviceType`.
    static func deviceType(_ type: ZHADeviceType) -> String {
        switch type {
        case .coordinator: uiPanelConfigZhaVisualizationCoordinator
        case .router: uiPanelConfigZhaVisualizationRouter
        case .endDevice: uiPanelConfigZhaVisualizationEndDevice
        case .greenPower: uiPanelConfigZhaVisualizationGreenPower
        case .unknown: uiDialogsZhaDeviceInfoUnknown
        }
    }

    /// `ui.panel.config.zha.device_pairing_card.<status>`
    static func pairingTitle(_ status: ZHAPairingStatus) -> String {
        switch status {
        case .paired: uiPanelConfigZhaDevicePairingCardPAIRED
        case .interviewComplete: uiPanelConfigZhaDevicePairingCardINTERVIEWCOMPLETE
        case .configured: uiPanelConfigZhaDevicePairingCardCONFIGURED
        case .initialized: uiPanelConfigZhaDevicePairingCardINITIALIZED
        case .unknown: ""
        }
    }

    /// `ui.panel.config.zha.device_pairing_card.<status>_status_text`
    static func pairingStatusText(_ status: ZHAPairingStatus) -> String {
        switch status {
        case .paired: uiPanelConfigZhaDevicePairingCardPAIREDStatusText
        case .interviewComplete: uiPanelConfigZhaDevicePairingCardINTERVIEWCOMPLETEStatusText
        case .configured: uiPanelConfigZhaDevicePairingCardCONFIGUREDStatusText
        case .initialized: uiPanelConfigZhaDevicePairingCardINITIALIZEDStatusText
        case .unknown: ""
        }
    }

    /// `ui.panel.config.zha.device_page.tabs.<tab>`
    static func deviceTab(_ tab: ZHADeviceTab) -> String {
        switch tab {
        case .clusters: uiPanelConfigZhaDevicePageTabsClusters
        case .bindings: uiPanelConfigZhaDevicePageTabsBindings
        case .signature: uiPanelConfigZhaDevicePageTabsSignature
        case .neighbors: uiPanelConfigZhaDevicePageTabsNeighbors
        }
    }

    /// `ui.panel.config.zha.network_health.signal_<band>`, with how many devices are in it.
    static func signalBand(_ band: ZHASignalBand, _ count: Int) -> String {
        switch band {
        case .strong: uiPanelConfigZhaNetworkHealthSignalStrong(count: count)
        case .fair: uiPanelConfigZhaNetworkHealthSignalFair(count: count)
        case .weak: uiPanelConfigZhaNetworkHealthSignalWeak(count: count)
        case .offline: uiPanelConfigZhaNetworkHealthSignalOffline(count: count)
        case .unknown: "\(count)"
        }
    }

    /// `ui.panel.config.zha.network_health.<finding>`
    static func finding(_ finding: ZHAHealthFinding) -> String {
        switch finding {
        case .offline: uiPanelConfigZhaNetworkHealthOffline
        case .setupUnfinished: uiPanelConfigZhaNetworkHealthSetupUnfinished
        case .weakSignal: uiPanelConfigZhaNetworkHealthWeakSignal
        case .lowBattery: uiPanelConfigZhaNetworkHealthLowBattery
        }
    }

    /// How many entities an endpoint has: `groups.no_entities`, `entity_count`, `entity_count_plural`.
    static func entitySummary(_ count: Int) -> String {
        switch count {
        case 0: uiPanelConfigZhaGroupsNoEntities
        case 1: uiPanelConfigZhaGroupsEntityCount(count: count)
        default: uiPanelConfigZhaGroupsEntityCountPlural(count: count)
        }
    }
}
