import Foundation

/// The words the Z-Wave pages look up by a value of a fixed vocabulary.
extension FrontendStrings {
    /// `ui.panel.config.zwave_js.rf_regions.<region>`: a region the server has not reported yet,
    /// or one this version does not know, reads "Unknown".
    static func rfRegion(_ region: ZWaveJSRFRegion?) -> String {
        switch region {
        case .europe: uiPanelConfigZwaveJsRfRegionsEurope
        case .usa: uiPanelConfigZwaveJsRfRegionsUsa
        case .australiaNewZealand: uiPanelConfigZwaveJsRfRegionsAustraliaNewZealand
        case .hongKong: uiPanelConfigZwaveJsRfRegionsHongKong
        case .india: uiPanelConfigZwaveJsRfRegionsIndia
        case .israel: uiPanelConfigZwaveJsRfRegionsIsrael
        case .russia: uiPanelConfigZwaveJsRfRegionsRussia
        case .china: uiPanelConfigZwaveJsRfRegionsChina
        case .usaLongRange: uiPanelConfigZwaveJsRfRegionsUsaLongRange
        case .europeLongRange: uiPanelConfigZwaveJsRfRegionsEuropeLongRange
        case .japan: uiPanelConfigZwaveJsRfRegionsJapan
        case .korea: uiPanelConfigZwaveJsRfRegionsKorea
        case .defaultEU: uiPanelConfigZwaveJsRfRegionsDefaultEu
        case .unknown, nil: uiPanelConfigZwaveJsRfRegionsUnknown
        }
    }

    /// `ui.panel.config.zwave_js.security_classes.<class>.title`
    static func securityClass(_ securityClass: ZWaveJSSecurityClass) -> String {
        switch securityClass {
        case .none: uiPanelConfigZwaveJsSecurityClassesNoneTitle
        case .s2Unauthenticated: uiPanelConfigZwaveJsSecurityClassesS2UnauthenticatedTitle
        case .s2Authenticated: uiPanelConfigZwaveJsSecurityClassesS2AuthenticatedTitle
        case .s2AccessControl: uiPanelConfigZwaveJsSecurityClassesS2AccessControlTitle
        case .s0Legacy: uiPanelConfigZwaveJsSecurityClassesS0LegacyTitle
        case .temporary, .unknown: securityClass.name
        }
    }

    /// `ui.panel.config.zwave_js.dashboard.statistics.<figure>.label` and `.tooltip`.
    static func statistic(_ figure: ZWaveJSControllerStatistics.Figure) -> (label: String, tooltip: String) {
        switch figure {
        case .messagesTX: (
                uiPanelConfigZwaveJsDashboardStatisticsMessagesTxLabel,
                uiPanelConfigZwaveJsDashboardStatisticsMessagesTxTooltip
            )
        case .messagesRX: (
                uiPanelConfigZwaveJsDashboardStatisticsMessagesRxLabel,
                uiPanelConfigZwaveJsDashboardStatisticsMessagesRxTooltip
            )
        case .messagesDroppedTX: (
                uiPanelConfigZwaveJsDashboardStatisticsMessagesDroppedTxLabel,
                uiPanelConfigZwaveJsDashboardStatisticsMessagesDroppedTxTooltip
            )
        case .messagesDroppedRX: (
                uiPanelConfigZwaveJsDashboardStatisticsMessagesDroppedRxLabel,
                uiPanelConfigZwaveJsDashboardStatisticsMessagesDroppedRxTooltip
            )
        case .nak: (
                uiPanelConfigZwaveJsDashboardStatisticsNakLabel,
                uiPanelConfigZwaveJsDashboardStatisticsNakTooltip
            )
        case .can: (
                uiPanelConfigZwaveJsDashboardStatisticsCanLabel,
                uiPanelConfigZwaveJsDashboardStatisticsCanTooltip
            )
        case .timeoutACK: (
                uiPanelConfigZwaveJsDashboardStatisticsTimeoutAckLabel,
                uiPanelConfigZwaveJsDashboardStatisticsTimeoutAckTooltip
            )
        case .timeoutResponse: (
                uiPanelConfigZwaveJsDashboardStatisticsTimeoutResponseLabel,
                uiPanelConfigZwaveJsDashboardStatisticsTimeoutResponseTooltip
            )
        case .timeoutCallback: (
                uiPanelConfigZwaveJsDashboardStatisticsTimeoutCallbackLabel,
                uiPanelConfigZwaveJsDashboardStatisticsTimeoutCallbackTooltip
            )
        }
    }

    /// The title of a step of the dialog that adds a device
    /// (`ui.panel.config.zwave_js.add_node.<key>`, ``ZWaveJSAddNodeStage/titleKey``).
    static func addNodeTitle(for stage: ZWaveJSAddNodeStage) -> String {
        switch stage.titleKey {
        case "qr.scan_code": uiPanelConfigZwaveJsAddNodeQrScanCode
        case "qr.manual.title": uiPanelConfigZwaveJsAddNodeQrManualTitle
        case "qr.other_add_options": uiPanelConfigZwaveJsAddNodeQrOtherAddOptions
        case "searching_devices": uiPanelConfigZwaveJsAddNodeSearchingDevices
        case "specific_device.title": uiPanelConfigZwaveJsAddNodeSpecificDeviceTitle
        case "security_options": uiPanelConfigZwaveJsAddNodeSecurityOptions
        case "validate_dsk_pin.title": uiPanelConfigZwaveJsAddNodeValidateDskPinTitle
        case "configure_device.title": uiPanelConfigZwaveJsAddNodeConfigureDeviceTitle
        case "added_insecure.title": uiPanelConfigZwaveJsAddNodeAddedInsecureTitle
        case "grant_security_classes.title": uiPanelConfigZwaveJsAddNodeGrantSecurityClassesTitle
        case "add_device_failed": uiPanelConfigZwaveJsAddNodeAddDeviceFailed
        default: uiPanelConfigZwaveJsAddNodeTitle
        }
    }

    /// `ui.panel.config.zwave_js.add_node.added_insecure.low_security_reason.<reason>`
    static func lowSecurityReason(_ reason: Int) -> String? {
        switch reason {
        case 0: uiPanelConfigZwaveJsAddNodeAddedInsecureLowSecurityReason0
        case 1: uiPanelConfigZwaveJsAddNodeAddedInsecureLowSecurityReason1
        case 2: uiPanelConfigZwaveJsAddNodeAddedInsecureLowSecurityReason2
        case 3: uiPanelConfigZwaveJsAddNodeAddedInsecureLowSecurityReason3
        case 4: uiPanelConfigZwaveJsAddNodeAddedInsecureLowSecurityReason4
        case 5: uiPanelConfigZwaveJsAddNodeAddedInsecureLowSecurityReason5
        case 6: uiPanelConfigZwaveJsAddNodeAddedInsecureLowSecurityReason6
        case 7: uiPanelConfigZwaveJsAddNodeAddedInsecureLowSecurityReason7
        case 8: uiPanelConfigZwaveJsAddNodeAddedInsecureLowSecurityReason8
        case 9: uiPanelConfigZwaveJsAddNodeAddedInsecureLowSecurityReason9
        default: nil
        }
    }

    /// The name of the security strategy a search runs with, as the searching step writes it:
    /// S0, insecure, or the default.
    static func strategyName(_ strategy: ZWaveJSInclusionStrategy) -> String {
        switch strategy {
        case .securityS0: uiPanelConfigZwaveJsAddNodeSelectStrategyS0Label
        case .insecure: uiPanelConfigZwaveJsAddNodeSelectStrategyInsecureLabel
        default: uiPanelConfigZwaveJsAddNodeSelectStrategyDefaultLabel
        }
    }
}
