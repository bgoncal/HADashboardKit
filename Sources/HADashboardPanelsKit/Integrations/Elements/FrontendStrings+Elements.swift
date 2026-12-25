import HADashboardUIKit

extension FrontendStrings {
    /// `ui.dialogs.zha_device_info.buttons.<action>`
    static func deviceAction(_ action: ZHADeviceAction) -> String {
        switch action {
        case .reconfigure: uiDialogsZhaDeviceInfoButtonsReconfigure
        case .add: uiDialogsZhaDeviceInfoButtonsAdd
        case .manage: uiDialogsZhaDeviceInfoButtonsManage
        case .viewNetwork: uiDialogsZhaDeviceInfoButtonsViewNetwork
        case .remove: uiDialogsZhaDeviceInfoButtonsRemove
        }
    }
}

extension FrontendStrings {
    /// `ui.panel.config.zwave_js.device_info.<action>`, and the few the frontend words otherwise.
    static func deviceAction(_ action: ZWaveJSDeviceAction) -> String {
        switch action {
        case .addNode: uiPanelConfigZwaveJsCommonAddNode
        case .deviceConfig: uiPanelConfigZwaveJsDeviceInfoDeviceConfig
        case .reinterview: uiPanelConfigZwaveJsDeviceInfoReinterviewDevice
        case .refreshValues: uiPanelConfigZwaveJsDeviceInfoRefreshValues
        case .rebuildRoutes: uiPanelConfigZwaveJsDeviceInfoRebuildRoutes
        case .nodeStatistics: uiPanelConfigZwaveJsDeviceInfoNodeStatistics
        case .manageCredentials: uiPanelConfigZwaveJsCredentialsManage
        case .updateFirmware: uiPanelConfigZwaveJsDeviceInfoUpdateFirmware
        case .hardResetController: uiPanelConfigZwaveJsDeviceInfoHardResetController
        case .remove, .unprovision: uiCommonRemove
        }
    }
}

extension FrontendStrings {
    /// `ui.panel.config.zwave_js.route_statistics.protocol.protocol_data_rate.<rate>`
    static func routeProtocol(_ rate: ZWaveJSProtocolDataRate) -> String {
        switch rate {
        case .zwave9k6: uiPanelConfigZwaveJsRouteStatisticsProtocolProtocolDataRateZWave9k6
        case .zwave40k: uiPanelConfigZwaveJsRouteStatisticsProtocolProtocolDataRateZWave40k
        case .zwave100k: uiPanelConfigZwaveJsRouteStatisticsProtocolProtocolDataRateZWave100k
        case .longRange100k: uiPanelConfigZwaveJsRouteStatisticsProtocolProtocolDataRateLongRange100k
        case .unknown: ""
        }
    }

    /// `ui.panel.config.zwave_js.route_statistics.data_rate.protocol_data_rate.<rate>`
    static func routeDataRate(_ rate: ZWaveJSProtocolDataRate) -> String {
        switch rate {
        case .zwave9k6: uiPanelConfigZwaveJsRouteStatisticsDataRateProtocolDataRateZWave9k6
        case .zwave40k: uiPanelConfigZwaveJsRouteStatisticsDataRateProtocolDataRateZWave40k
        case .zwave100k: uiPanelConfigZwaveJsRouteStatisticsDataRateProtocolDataRateZWave100k
        case .longRange100k: uiPanelConfigZwaveJsRouteStatisticsDataRateProtocolDataRateLongRange100k
        case .unknown: ""
        }
    }
}

extension FrontendStrings {
    /// `ui.panel.config.matter.device_actions.<action>`
    static func deviceAction(_ action: MatterDeviceAction) -> String {
        switch action {
        case .openCommissioningWindow: uiPanelConfigMatterDeviceActionsOpenCommissioningWindow
        case .manageFabrics: uiPanelConfigMatterDeviceActionsManageFabrics
        case .reinterview: uiPanelConfigMatterDeviceActionsReinterviewDevice
        case .viewThreadNetwork: uiPanelConfigMatterDeviceActionsViewThreadNetwork
        case .manageLock: uiPanelConfigMatterDeviceActionsManageLock
        case .ping: uiPanelConfigMatterDeviceActionsPingDevice
        }
    }

    /// `ui.panel.config.matter.lock.events.types.<type>`; the type's own name for one that has no
    /// words.
    static func lockEvent(_ type: MatterLockEventType) -> String {
        switch type {
        case .lock: uiPanelConfigMatterLockEventsTypesLock
        case .unlock: uiPanelConfigMatterLockEventsTypesUnlock
        case .lockJammed: uiPanelConfigMatterLockEventsTypesLockJammed
        case .lockFailure: uiPanelConfigMatterLockEventsTypesLockFailure
        case .invalidPin: uiPanelConfigMatterLockEventsTypesInvalidPin
        case .unknown: type.rawValue
        }
    }

    /// `ui.panel.config.matter.lock.users.user_type.<type>`
    static func lockUserType(_ type: MatterLockUserType) -> String {
        switch type {
        case .unrestrictedUser: uiPanelConfigMatterLockUsersUserTypeUnrestrictedUser
        case .yearDayScheduleUser: uiPanelConfigMatterLockUsersUserTypeYearDayScheduleUser
        case .weekDayScheduleUser: uiPanelConfigMatterLockUsersUserTypeWeekDayScheduleUser
        case .programmingUser: uiPanelConfigMatterLockUsersUserTypeProgrammingUser
        case .nonAccessUser: uiPanelConfigMatterLockUsersUserTypeNonAccessUser
        case .forcedUser: uiPanelConfigMatterLockUsersUserTypeForcedUser
        case .disposableUser: uiPanelConfigMatterLockUsersUserTypeDisposableUser
        case .expiringUser: uiPanelConfigMatterLockUsersUserTypeExpiringUser
        case .scheduleRestrictedUser: uiPanelConfigMatterLockUsersUserTypeScheduleRestrictedUser
        case .remoteOnlyUser: uiPanelConfigMatterLockUsersUserTypeRemoteOnlyUser
        case .unknown: type.rawValue
        }
    }

    /// `ui.panel.config.matter.lock.users.user_types.<type>.label` and `.description`, for the
    /// kinds of access the editor offers; any other kind goes by its name alone.
    static func lockSimpleUserType(_ type: MatterLockUserType) -> (label: String, description: String?) {
        switch type {
        case .unrestrictedUser:
            (
                uiPanelConfigMatterLockUsersUserTypesUnrestrictedUserLabel,
                uiPanelConfigMatterLockUsersUserTypesUnrestrictedUserDescription
            )
        case .disposableUser:
            (
                uiPanelConfigMatterLockUsersUserTypesDisposableUserLabel,
                uiPanelConfigMatterLockUsersUserTypesDisposableUserDescription
            )
        default:
            (lockUserType(type), nil)
        }
    }

    /// `ui.panel.config.matter.lock.errors.<error>`
    static func lockFormError(_ error: MatterLockUserFormError) -> String {
        switch error {
        case .nameRequired: uiPanelConfigMatterLockErrorsNameRequired
        case .pinRequired: uiPanelConfigMatterLockErrorsPinRequired
        case let .pinLength(minimum, maximum): uiPanelConfigMatterLockErrorsPinLength(
                min: String(minimum),
                max: String(maximum)
            )
        case .pinDigitsOnly: uiPanelConfigMatterLockErrorsPinDigitsOnly
        }
    }

    /// `ui.panel.config.matter.network_type.<type>`
    static func networkType(_ type: MatterNetworkType) -> String {
        switch type {
        case .thread: uiPanelConfigMatterNetworkTypeThread
        case .wifi: uiPanelConfigMatterNetworkTypeWifi
        case .ethernet: uiPanelConfigMatterNetworkTypeEthernet
        case .unknown: uiPanelConfigMatterNetworkTypeUnknown
        }
    }

    /// `ui.panel.config.matter.node_type.<type>`
    static func nodeType(_ type: MatterNodeType) -> String {
        switch type {
        case .endDevice: uiPanelConfigMatterNodeTypeEndDevice
        case .sleepyEndDevice: uiPanelConfigMatterNodeTypeSleepyEndDevice
        case .routingEndDevice: uiPanelConfigMatterNodeTypeRoutingEndDevice
        case .bridge: uiPanelConfigMatterNodeTypeBridge
        case .unknown: uiPanelConfigMatterNodeTypeUnknown
        }
    }
}
