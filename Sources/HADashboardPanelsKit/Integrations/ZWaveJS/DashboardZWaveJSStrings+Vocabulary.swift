import Foundation

/// The words the Z-Wave pages look up by a value of a fixed vocabulary.
extension DashboardZWaveJSStrings {
    /// `ui.panel.config.zwave_js.rf_regions.<region>`: a region the server has not reported yet,
    /// or one this version does not know, reads "Unknown".
    func rfRegion(_ region: ZWaveJSRFRegion?) -> String {
        switch region {
        case .europe: rfRegionsEurope
        case .usa: rfRegionsUsa
        case .australiaNewZealand: rfRegionsAustraliaNewZealand
        case .hongKong: rfRegionsHongKong
        case .india: rfRegionsIndia
        case .israel: rfRegionsIsrael
        case .russia: rfRegionsRussia
        case .china: rfRegionsChina
        case .usaLongRange: rfRegionsUsaLongRange
        case .europeLongRange: rfRegionsEuropeLongRange
        case .japan: rfRegionsJapan
        case .korea: rfRegionsKorea
        case .defaultEU: rfRegionsDefaultEu
        case .unknown, nil: rfRegionsUnknown
        }
    }

    /// `ui.panel.config.zwave_js.security_classes.<class>.title`
    func securityClass(_ securityClass: ZWaveJSSecurityClass) -> String {
        switch securityClass {
        case .none: securityClassesNoneTitle
        case .s2Unauthenticated: securityClassesS2UnauthenticatedTitle
        case .s2Authenticated: securityClassesS2AuthenticatedTitle
        case .s2AccessControl: securityClassesS2AccessControlTitle
        case .s0Legacy: securityClassesS0LegacyTitle
        case .temporary, .unknown: securityClass.name
        }
    }

    /// `ui.panel.config.zwave_js.dashboard.statistics.<figure>.label` and `.tooltip`.
    func statistic(_ figure: ZWaveJSControllerStatistics.Figure) -> (label: String, tooltip: String) {
        switch figure {
        case .messagesTX: (dashboardStatisticsMessagesTxLabel, dashboardStatisticsMessagesTxTooltip)
        case .messagesRX: (dashboardStatisticsMessagesRxLabel, dashboardStatisticsMessagesRxTooltip)
        case .messagesDroppedTX: (dashboardStatisticsMessagesDroppedTxLabel, dashboardStatisticsMessagesDroppedTxTooltip)
        case .messagesDroppedRX: (dashboardStatisticsMessagesDroppedRxLabel, dashboardStatisticsMessagesDroppedRxTooltip)
        case .nak: (dashboardStatisticsNakLabel, dashboardStatisticsNakTooltip)
        case .can: (dashboardStatisticsCanLabel, dashboardStatisticsCanTooltip)
        case .timeoutACK: (dashboardStatisticsTimeoutAckLabel, dashboardStatisticsTimeoutAckTooltip)
        case .timeoutResponse: (dashboardStatisticsTimeoutResponseLabel, dashboardStatisticsTimeoutResponseTooltip)
        case .timeoutCallback: (dashboardStatisticsTimeoutCallbackLabel, dashboardStatisticsTimeoutCallbackTooltip)
        }
    }
}
