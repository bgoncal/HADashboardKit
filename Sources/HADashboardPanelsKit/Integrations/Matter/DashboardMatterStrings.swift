import Foundation

/// The words of the Matter panel, in English unless the host hands translations in through
/// ``DashboardIntegrationsStrings``. A value with arguments is a function of them, in the order
/// they first appear in the frontend's text.
///
/// The English is the frontend's (`src/translations/en.json`), key by key: a property is named
/// after its key.
public struct DashboardMatterStrings {
    // MARK: `ui.panel.config.matter`

    /// `ui.panel.config.matter.panel.thread_panel`
    public var panelThreadPanel = "Thread settings"
    /// `ui.panel.config.matter.panel.thread_panel_description`
    public var panelThreadPanelDescription = "Manage Thread network settings"
    /// `ui.panel.config.matter.panel.add_device`
    public var panelAddDevice = "Add device"
    /// `ui.panel.config.matter.panel.status_online`
    public var panelStatusOnline = "Online"
    /// `ui.panel.config.matter.panel.status_offline`
    public var panelStatusOffline = "Offline"
    /// `ui.panel.config.matter.panel.devices_offline`: "{count} offline"
    public var panelDevicesOffline: (Int) -> String = { count in
        "\(count) offline"
    }
    /// `ui.panel.config.matter.panel.my_network_title`
    public var panelMyNetworkTitle = "My network"
    /// `ui.panel.config.matter.panel.show_map`
    public var panelShowMap = "Show map"
    /// `ui.panel.config.matter.panel.devices`: "{count, plural,\n  one {# device}\n  other {# devices}\n}"
    public var panelDevices: (Int) -> String = { count in
        "\((count == 1 ? "\(count) device" : "\(count) devices"))"
    }
    /// `ui.panel.config.matter.panel.device_count`: "{count, plural,\n  one {# device}\n  other {# devices}\n}"
    public var panelDeviceCount: (Int) -> String = { count in
        "\((count == 1 ? "\(count) device" : "\(count) devices"))"
    }
    /// `ui.panel.config.matter.panel.entity_count`: "{count, plural,\n  one {# entity}\n  other {# entities}\n}"
    public var panelEntityCount: (Int) -> String = { count in
        "\((count == 1 ? "\(count) entity" : "\(count) entities"))"
    }
    /// `ui.panel.config.matter.panel.options_title`
    public var panelOptionsTitle = "Options"
    /// `ui.panel.config.matter.panel.options_description`
    public var panelOptionsDescription = "Adding devices and network settings"
    /// `ui.panel.config.matter.panel.mobile_app_commisioning`
    public var panelMobileAppCommisioning = "Add with Companion app"
    /// `ui.panel.config.matter.panel.mobile_app_commisioning_description`
    public var panelMobileAppCommisioningDescription = "Add a device by scanning its setup code"
    /// `ui.panel.config.matter.panel.mobile_app_commisioning_action`
    public var panelMobileAppCommisioningAction = "Start"
    /// `ui.panel.config.matter.panel.commission_device`
    public var panelCommissionDevice = "Add manually"
    /// `ui.panel.config.matter.panel.commission_device_description`
    public var panelCommissionDeviceDescription = "Add a device by entering its setup code"
    /// `ui.panel.config.matter.panel.commission_device_action`
    public var panelCommissionDeviceAction = "Add"
    /// `ui.panel.config.matter.panel.add_shared_device`
    public var panelAddSharedDevice = "Add shared device"
    /// `ui.panel.config.matter.panel.add_shared_device_description`
    public var panelAddSharedDeviceDescription = "Accept a device shared from another controller"
    /// `ui.panel.config.matter.panel.add_shared_device_action`
    public var panelAddSharedDeviceAction = "Add"
    /// `ui.panel.config.matter.panel.set_wifi_credentials`
    public var panelSetWifiCredentials = "Set Wi-Fi credentials"
    /// `ui.panel.config.matter.panel.set_wifi_credentials_description`
    public var panelSetWifiCredentialsDescription = "Set the Wi-Fi credentials for Matter devices"
    /// `ui.panel.config.matter.panel.set_wifi_credentials_action`
    public var panelSetWifiCredentialsAction = "Set"
    /// `ui.panel.config.matter.panel.set_thread_credentials`
    public var panelSetThreadCredentials = "Set Thread credentials"
    /// `ui.panel.config.matter.panel.set_thread_credentials_description`
    public var panelSetThreadCredentialsDescription = "Set the Active Operational Dataset for Matter devices"
    /// `ui.panel.config.matter.panel.set_thread_credentials_action`
    public var panelSetThreadCredentialsAction = "Set"
    /// `ui.panel.config.matter.panel.prompts.network_name.title`
    public var panelPromptsNetworkNameTitle = "Network name"
    /// `ui.panel.config.matter.panel.prompts.network_name.input_label`
    public var panelPromptsNetworkNameInputLabel = "Network name"
    /// `ui.panel.config.matter.panel.prompts.network_name.confirm`
    public var panelPromptsNetworkNameConfirm = "Continue"
    /// `ui.panel.config.matter.panel.prompts.passcode.title`
    public var panelPromptsPasscodeTitle = "Passcode"
    /// `ui.panel.config.matter.panel.prompts.passcode.input_label`
    public var panelPromptsPasscodeInputLabel = "Code"
    /// `ui.panel.config.matter.panel.prompts.passcode.confirm`
    public var panelPromptsPasscodeConfirm = "Set Wi-Fi"
    /// `ui.panel.config.matter.panel.prompts.commission_device.title`
    public var panelPromptsCommissionDeviceTitle = "Add device"
    /// `ui.panel.config.matter.panel.prompts.commission_device.input_label`
    public var panelPromptsCommissionDeviceInputLabel = "Code"
    /// `ui.panel.config.matter.panel.prompts.commission_device.confirm`
    public var panelPromptsCommissionDeviceConfirm = "Add"
    /// `ui.panel.config.matter.panel.prompts.add_shared_device.title`
    public var panelPromptsAddSharedDeviceTitle = "Add shared device"
    /// `ui.panel.config.matter.panel.prompts.add_shared_device.input_label`
    public var panelPromptsAddSharedDeviceInputLabel = "PIN"
    /// `ui.panel.config.matter.panel.prompts.add_shared_device.confirm`
    public var panelPromptsAddSharedDeviceConfirm = "Accept device"
    /// `ui.panel.config.matter.panel.prompts.set_thread.title`
    public var panelPromptsSetThreadTitle = "Set Thread credentials"
    /// `ui.panel.config.matter.panel.prompts.set_thread.input_label`
    public var panelPromptsSetThreadInputLabel = "Active Operational Dataset (TLV)"
    /// `ui.panel.config.matter.panel.prompts.set_thread.confirm`
    public var panelPromptsSetThreadConfirm = "Set Thread"
    /// `ui.panel.config.matter.visualization.header`
    public var visualizationHeader = "Network visualization"
    /// `ui.panel.config.matter.visualization.refresh_topology`
    public var visualizationRefreshTopology = "Refresh topology"
    /// `ui.panel.config.matter.visualization.border_router`
    public var visualizationBorderRouter = "Border router"
    /// `ui.panel.config.matter.visualization.router`
    public var visualizationRouter = "Router"
    /// `ui.panel.config.matter.visualization.end_device`
    public var visualizationEndDevice = "End device"
    /// `ui.panel.config.matter.visualization.wifi_ap`
    public var visualizationWifiAp = "Wi-Fi access point"
    /// `ui.panel.config.matter.visualization.offline`
    public var visualizationOffline = "Offline"
    /// `ui.panel.config.matter.visualization.online`
    public var visualizationOnline = "Online"
    /// `ui.panel.config.matter.visualization.unknown_device`
    public var visualizationUnknownDevice = "Unknown device"
    /// `ui.panel.config.matter.visualization.unknown_devices`
    public var visualizationUnknownDevices = "Unknown devices"
    /// `ui.panel.config.matter.visualization.bridged`
    public var visualizationBridged = "Bridged"
    /// `ui.panel.config.matter.visualization.bridged_device`
    public var visualizationBridgedDevice = "Bridged device"
    /// `ui.panel.config.matter.visualization.bridged_devices`
    public var visualizationBridgedDevices = "Bridged devices"
    /// `ui.panel.config.matter.visualization.show_bridged_devices`
    public var visualizationShowBridgedDevices = "Select to show the bridged devices"
    /// `ui.panel.config.matter.visualization.hide_bridged_devices`
    public var visualizationHideBridgedDevices = "Select to hide the bridged devices"
    /// `ui.panel.config.matter.visualization.bridged_by`
    public var visualizationBridgedBy = "Connected via"
    /// `ui.panel.config.matter.visualization.node`: "Node {node_id}"
    public var visualizationNode: (String) -> String = { nodeId in
        "Node \(nodeId)"
    }
    /// `ui.panel.config.matter.visualization.node_id`
    public var visualizationNodeId = "Node ID"
    /// `ui.panel.config.matter.visualization.network`
    public var visualizationNetwork = "Network"
    /// `ui.panel.config.matter.visualization.role`
    public var visualizationRole = "Role"
    /// `ui.panel.config.matter.visualization.status`
    public var visualizationStatus = "Status"
    /// `ui.panel.config.matter.visualization.manufacturer`
    public var visualizationManufacturer = "Manufacturer"
    /// `ui.panel.config.matter.visualization.model`
    public var visualizationModel = "Model"
    /// `ui.panel.config.matter.visualization.area`
    public var visualizationArea = "Area"
    /// `ui.panel.config.matter.visualization.last_seen`
    public var visualizationLastSeen = "Last seen"
    /// `ui.panel.config.matter.visualization.via_route_table`
    public var visualizationViaRouteTable = "Learned from routing table"
    /// `ui.panel.config.matter.visualization.empty`
    public var visualizationEmpty = "No network topology data is available yet."
    /// `ui.panel.config.matter.visualization.not_supported`
    public var visualizationNotSupported =
        "The connected Matter server does not support network topology. Update your Matter server "
            + "to use this feature."
    /// `ui.panel.config.matter.visualization.error_loading`: "Failed to load the network topology: {error}"
    public var visualizationErrorLoading: (String) -> String = { error in
        "Failed to load the network topology: \(error)"
    }
    /// `ui.panel.config.matter.visualization.strength.strong`
    public var visualizationStrengthStrong = "Strong"
    /// `ui.panel.config.matter.visualization.strength.medium`
    public var visualizationStrengthMedium = "Medium"
    /// `ui.panel.config.matter.visualization.strength.weak`
    public var visualizationStrengthWeak = "Weak"
    /// `ui.panel.config.matter.visualization.strength.none`
    public var visualizationStrengthNone = "None"
    /// `ui.panel.config.matter.visualization.strength.unknown`
    public var visualizationStrengthUnknown = "Unknown"
    /// `ui.panel.config.matter.visualization.roles.leader`
    public var visualizationRolesLeader = "Leader"
    /// `ui.panel.config.matter.visualization.roles.router`
    public var visualizationRolesRouter = "Router"
    /// `ui.panel.config.matter.visualization.roles.reed`
    public var visualizationRolesReed = "Router-eligible end device"
    /// `ui.panel.config.matter.visualization.roles.end_device`
    public var visualizationRolesEndDevice = "End device"
    /// `ui.panel.config.matter.visualization.roles.sleepy_end_device`
    public var visualizationRolesSleepyEndDevice = "Sleepy end device"
    /// `ui.panel.config.matter.visualization.roles.unassigned`
    public var visualizationRolesUnassigned = "Unassigned"
    /// `ui.panel.config.matter.visualization.roles.station`
    public var visualizationRolesStation = "Station"
    /// `ui.panel.config.matter.visualization.roles.ap`
    public var visualizationRolesAp = "Access point"
    /// `ui.panel.config.matter.network_type.thread`
    public var networkTypeThread = "Thread"
    /// `ui.panel.config.matter.network_type.wifi`
    public var networkTypeWifi = "Wi-Fi"
    /// `ui.panel.config.matter.network_type.ethernet`
    public var networkTypeEthernet = "Ethernet"
    /// `ui.panel.config.matter.network_type.unknown`
    public var networkTypeUnknown = "Unknown"
    /// `ui.panel.config.matter.node_type.end_device`
    public var nodeTypeEndDevice = "End device"
    /// `ui.panel.config.matter.node_type.sleepy_end_device`
    public var nodeTypeSleepyEndDevice = "Sleepy end device"
    /// `ui.panel.config.matter.node_type.routing_end_device`
    public var nodeTypeRoutingEndDevice = "Routing end device"
    /// `ui.panel.config.matter.node_type.bridge`
    public var nodeTypeBridge = "Bridge"
    /// `ui.panel.config.matter.node_type.unknown`
    public var nodeTypeUnknown = "Unknown"
    /// `ui.panel.config.matter.device_info.matter_info`
    public var deviceInfoMatterInfo = "Matter info"
    /// `ui.panel.config.matter.device_info.node_id`
    public var deviceInfoNodeId = "Node ID"
    /// `ui.panel.config.matter.device_info.network_type`
    public var deviceInfoNetworkType = "Network type"
    /// `ui.panel.config.matter.device_info.node_type`
    public var deviceInfoNodeType = "Device type"
    /// `ui.panel.config.matter.device_info.network_name`
    public var deviceInfoNetworkName = "Network name"
    /// `ui.panel.config.matter.device_info.ip_adresses`
    public var deviceInfoIpAdresses = "IP address(es)"
    /// `ui.panel.config.matter.device_info.mac_address`
    public var deviceInfoMacAddress = "MAC address"
    /// `ui.panel.config.matter.device_info.available`
    public var deviceInfoAvailable = "Available?"
    /// `ui.panel.config.matter.device_actions.reinterview_device`
    public var deviceActionsReinterviewDevice = "Re-interview device"
    /// `ui.panel.config.matter.device_actions.ping_device`
    public var deviceActionsPingDevice = "Ping device"
    /// `ui.panel.config.matter.device_actions.open_commissioning_window`
    public var deviceActionsOpenCommissioningWindow = "Share device"
    /// `ui.panel.config.matter.device_actions.manage_fabrics`
    public var deviceActionsManageFabrics = "Manage fabrics"
    /// `ui.panel.config.matter.device_actions.manage_lock`
    public var deviceActionsManageLock = "Manage access"
    /// `ui.panel.config.matter.device_actions.view_thread_network`
    public var deviceActionsViewThreadNetwork = "View Thread network"
    /// `ui.panel.config.matter.manage_fabrics.title`
    public var manageFabricsTitle = "Connected fabrics"
    /// `ui.panel.config.matter.manage_fabrics.fabrics`
    public var manageFabricsFabrics = "Manage the fabrics that have access to this device."
    /// `ui.panel.config.matter.manage_fabrics.remove_fabric_confirm_header`: "Remove {fabric} fabric from device?"
    public var manageFabricsRemoveFabricConfirmHeader: (String) -> String = { fabric in
        "Remove \(fabric) fabric from device?"
    }
    /// `ui.panel.config.matter.manage_fabrics.remove_fabric_confirm_text`
    public var manageFabricsRemoveFabricConfirmText: (String) -> String = { fabric in
        "Are you sure you want to remove \(fabric) from the device? You will not be able to control/access "
            + "the device from that ecosystem/fabric after this action!"
    }
    /// `ui.panel.config.matter.manage_fabrics.remove_fabric_failed_header`: "Remove {fabric} fabric failed"
    public var manageFabricsRemoveFabricFailedHeader: (String) -> String = { fabric in
        "Remove \(fabric) fabric failed"
    }
    /// `ui.panel.config.matter.manage_fabrics.remove_fabric_failed_text`
    public var manageFabricsRemoveFabricFailedText =
        "The action did not succeed, check the logs for more information."
    /// `ui.panel.config.matter.reinterview_node.title`
    public var reinterviewNodeTitle = "Re-interview a Matter device"
    /// `ui.panel.config.matter.reinterview_node.introduction`
    public var reinterviewNodeIntroduction =
        "Perform a full re-interview of a Matter device. Use this feature only if your device has "
            + "missing or incorrect functionality."
    /// `ui.panel.config.matter.reinterview_node.battery_device_warning`
    public var reinterviewNodeBatteryDeviceWarning =
        "You will need to wake battery-powered devices before starting the re-interview. Refer to "
            + "your device's manual for instructions on how to wake the device."
    /// `ui.panel.config.matter.reinterview_node.run_in_background`
    public var reinterviewNodeRunInBackground =
        "You can close this dialog and the interview will continue in the background."
    /// `ui.panel.config.matter.reinterview_node.start_reinterview`
    public var reinterviewNodeStartReinterview = "Start re-interview"
    /// `ui.panel.config.matter.reinterview_node.in_progress`
    public var reinterviewNodeInProgress = "The device is being interviewed. This may take some time."
    /// `ui.panel.config.matter.reinterview_node.interview_failed`
    public var reinterviewNodeInterviewFailed =
        "The device interview failed. Additional information may be available in the logs."
    /// `ui.panel.config.matter.reinterview_node.interview_complete`
    public var reinterviewNodeInterviewComplete = "Device interview complete."
    /// `ui.panel.config.matter.ping_node.title`
    public var pingNodeTitle = "Ping a Matter device"
    /// `ui.panel.config.matter.ping_node.introduction`
    public var pingNodeIntroduction =
        "This performs a (server-side) ping of your Matter device on all its (known) IP addresses."
    /// `ui.panel.config.matter.ping_node.battery_device_warning`
    public var pingNodeBatteryDeviceWarning =
        "Note that especially for battery-powered devices this can take a while. You may need to "
            + "wake up battery-powered devices before starting the pinging to speed up the process. Refer "
            + "to your device's manual for instructions on how to wake the device."
    /// `ui.panel.config.matter.ping_node.start_ping`
    public var pingNodeStartPing = "Start ping"
    /// `ui.panel.config.matter.ping_node.in_progress`
    public var pingNodeInProgress = "The device is being pinged. This may take some time."
    /// `ui.panel.config.matter.ping_node.ping_failed`
    public var pingNodePingFailed = "The device ping failed. Additional information may be available in the logs."
    /// `ui.panel.config.matter.ping_node.ping_complete`
    public var pingNodePingComplete = "Ping device complete."
    /// `ui.panel.config.matter.ping_node.no_ip_found`
    public var pingNodeNoIpFound = "The device ping failed. No IP addresses found for this device."
    /// `ui.panel.config.matter.open_commissioning_window.title`
    public var openCommissioningWindowTitle = "Share device"
    /// `ui.panel.config.matter.open_commissioning_window.description`
    public var openCommissioningWindowDescription: (String) -> String = { startCommissioning in
        "To continue, select \(startCommissioning). Home Assistant will then put your device in commissioning "
            + "mode, allowing it to pair with another Matter controller."
    }
    /// `ui.panel.config.matter.open_commissioning_window.prevent_misuse_description`
    public var openCommissioningWindowPreventMisuseDescription =
        "Note: Do not press the physical setup button on the device as this will reset it."
    /// `ui.panel.config.matter.open_commissioning_window.start_commissioning`
    public var openCommissioningWindowStartCommissioning = "Share device"
    /// `ui.panel.config.matter.open_commissioning_window.in_progress`
    public var openCommissioningWindowInProgress = "We're communicating with the device. This may take some time."
    /// `ui.panel.config.matter.open_commissioning_window.failed`
    public var openCommissioningWindowFailed =
        "The command failed. Additional information may be available in the logs."
    /// `ui.panel.config.matter.open_commissioning_window.success`
    public var openCommissioningWindowSuccess = "Your device is ready to be added to another Matter platform."
    /// `ui.panel.config.matter.open_commissioning_window.scan_code`
    public var openCommissioningWindowScanCode =
        "With their app, scan the QR code or enter the sharing code below to finish setup."
    /// `ui.panel.config.matter.open_commissioning_window.scan_code_add_to_apple_home`
    public var openCommissioningWindowScanCodeAddToAppleHome: (String) -> String = { button in
        "If you use Apple Home on this device, select \"\(button)\". Otherwise, scan the QR code "
            + "or enter the sharing code below in the other app to finish setup."
    }
    /// `ui.panel.config.matter.open_commissioning_window.scan_code_share_with_app`
    public var openCommissioningWindowScanCodeShareWithApp: (String) -> String = { button in
        "If the other app, such as Google Home, is on this device, select \"\(button)\". Otherwise, "
            + "scan the QR code or enter the sharing code below in that app to finish setup."
    }
    /// `ui.panel.config.matter.open_commissioning_window.copy_code`
    public var openCommissioningWindowCopyCode = "Copy code"
    /// `ui.panel.config.matter.open_commissioning_window.add_to_apple_home`
    public var openCommissioningWindowAddToAppleHome = "Add to Apple Home"
    /// `ui.panel.config.matter.open_commissioning_window.share_with_app`
    public var openCommissioningWindowShareWithApp = "Share with app"
    /// `ui.panel.config.matter.open_commissioning_window.share_failed`
    public var openCommissioningWindowShareFailed =
        "Couldn't share the device. Try again, or close this dialog to get a new code."
    /// `ui.panel.config.matter.open_commissioning_window.share_expired`
    public var openCommissioningWindowShareExpired = "This code has expired."
    /// `ui.panel.config.matter.open_commissioning_window.new_code`
    public var openCommissioningWindowNewCode = "Get new code"
    /// `ui.panel.config.matter.lock.manage`
    public var lockManage = "Manage access"
    /// `ui.panel.config.matter.lock.dialog_title`
    public var lockDialogTitle = "Manage access"
    /// `ui.panel.config.matter.lock.users.title`
    public var lockUsersTitle = "Users"
    /// `ui.panel.config.matter.lock.users.add`
    public var lockUsersAdd = "Add user"
    /// `ui.panel.config.matter.lock.users.edit`
    public var lockUsersEdit = "Edit user"
    /// `ui.panel.config.matter.lock.users.delete`
    public var lockUsersDelete = "Delete user"
    /// `ui.panel.config.matter.lock.users.name`
    public var lockUsersName = "Name"
    /// `ui.panel.config.matter.lock.users.status`
    public var lockUsersStatus = "Status"
    /// `ui.panel.config.matter.lock.users.type`
    public var lockUsersType = "Type"
    /// `ui.panel.config.matter.lock.users.credential_rule`
    public var lockUsersCredentialRule = "Credential rule"
    /// `ui.panel.config.matter.lock.users.credentials`
    public var lockUsersCredentials = "Credentials"
    /// `ui.panel.config.matter.lock.users.no_users`
    public var lockUsersNoUsers = "No users configured"
    /// `ui.panel.config.matter.lock.users.user_status.available`
    public var lockUsersUserStatusAvailable = "Available"
    /// `ui.panel.config.matter.lock.users.user_status.occupied_enabled`
    public var lockUsersUserStatusOccupiedEnabled = "Enabled"
    /// `ui.panel.config.matter.lock.users.user_status.occupied_disabled`
    public var lockUsersUserStatusOccupiedDisabled = "Disabled"
    /// `ui.panel.config.matter.lock.users.user_type.unrestricted_user`
    public var lockUsersUserTypeUnrestrictedUser = "Unrestricted"
    /// `ui.panel.config.matter.lock.users.user_type.year_day_schedule_user`
    public var lockUsersUserTypeYearDayScheduleUser = "Day-of-the-year schedule"
    /// `ui.panel.config.matter.lock.users.user_type.week_day_schedule_user`
    public var lockUsersUserTypeWeekDayScheduleUser = "Day-of-the-week schedule"
    /// `ui.panel.config.matter.lock.users.user_type.programming_user`
    public var lockUsersUserTypeProgrammingUser = "Programming"
    /// `ui.panel.config.matter.lock.users.user_type.non_access_user`
    public var lockUsersUserTypeNonAccessUser = "Non-access"
    /// `ui.panel.config.matter.lock.users.user_type.forced_user`
    public var lockUsersUserTypeForcedUser = "Forced"
    /// `ui.panel.config.matter.lock.users.user_type.disposable_user`
    public var lockUsersUserTypeDisposableUser = "Disposable"
    /// `ui.panel.config.matter.lock.users.user_type.expiring_user`
    public var lockUsersUserTypeExpiringUser = "Expiring"
    /// `ui.panel.config.matter.lock.users.user_type.schedule_restricted_user`
    public var lockUsersUserTypeScheduleRestrictedUser = "Schedule-restricted"
    /// `ui.panel.config.matter.lock.users.user_type.remote_only_user`
    public var lockUsersUserTypeRemoteOnlyUser = "Remote-only"
    /// `ui.panel.config.matter.lock.users.credential_rules.single`
    public var lockUsersCredentialRulesSingle = "Single credential"
    /// `ui.panel.config.matter.lock.users.credential_rules.dual`
    public var lockUsersCredentialRulesDual = "Dual credentials"
    /// `ui.panel.config.matter.lock.users.credential_rules.tri`
    public var lockUsersCredentialRulesTri = "Triple credentials"
    /// `ui.panel.config.matter.lock.users.user_types.unrestricted_user.label`
    public var lockUsersUserTypesUnrestrictedUserLabel = "Full access"
    /// `ui.panel.config.matter.lock.users.user_types.unrestricted_user.description`
    public var lockUsersUserTypesUnrestrictedUserDescription = "Can lock/unlock anytime, 24/7"
    /// `ui.panel.config.matter.lock.users.user_types.disposable_user.label`
    public var lockUsersUserTypesDisposableUserLabel = "One-time access"
    /// `ui.panel.config.matter.lock.users.user_types.disposable_user.description`
    public var lockUsersUserTypesDisposableUserDescription = "Code works once, then is deleted"
    /// `ui.panel.config.matter.lock.credentials.add`
    public var lockCredentialsAdd = "Add credential"
    /// `ui.panel.config.matter.lock.credentials.edit`
    public var lockCredentialsEdit = "Edit credential"
    /// `ui.panel.config.matter.lock.credentials.delete`
    public var lockCredentialsDelete = "Delete credential"
    /// `ui.panel.config.matter.lock.credentials.type`
    public var lockCredentialsType = "Type"
    /// `ui.panel.config.matter.lock.credentials.data`
    public var lockCredentialsData = "PIN code"
    /// `ui.panel.config.matter.lock.credentials.pin`
    public var lockCredentialsPin = "PIN"
    /// `ui.panel.config.matter.lock.credentials.types.pin`
    public var lockCredentialsTypesPin = "PIN code"
    /// `ui.panel.config.matter.lock.credentials.types.rfid`
    public var lockCredentialsTypesRfid = "RFID"
    /// `ui.panel.config.matter.lock.credentials.types.fingerprint`
    public var lockCredentialsTypesFingerprint = "Fingerprint"
    /// `ui.panel.config.matter.lock.credentials.types.finger_vein`
    public var lockCredentialsTypesFingerVein = "Finger vein"
    /// `ui.panel.config.matter.lock.credentials.types.face`
    public var lockCredentialsTypesFace = "Face"
    /// `ui.panel.config.matter.lock.credentials.types.aliro_credential`
    public var lockCredentialsTypesAliroCredential = "Aliro credential"
    /// `ui.panel.config.matter.lock.credentials.types.aliro_evictable`
    public var lockCredentialsTypesAliroEvictable = "Aliro evictable"
    /// `ui.panel.config.matter.lock.credentials.types.aliro_non_evictable`
    public var lockCredentialsTypesAliroNonEvictable = "Aliro non-evictable"
    /// `ui.panel.config.matter.lock.events.title`
    public var lockEventsTitle = "Recent lock events"
    /// `ui.panel.config.matter.lock.events.types.lock`
    public var lockEventsTypesLock = "Locked"
    /// `ui.panel.config.matter.lock.events.types.unlock`
    public var lockEventsTypesUnlock = "Unlocked"
    /// `ui.panel.config.matter.lock.events.types.lock_jammed`
    public var lockEventsTypesLockJammed = "Lock jammed"
    /// `ui.panel.config.matter.lock.events.types.lock_failure`
    public var lockEventsTypesLockFailure = "Lock failure"
    /// `ui.panel.config.matter.lock.events.types.invalid_pin`
    public var lockEventsTypesInvalidPin = "Invalid PIN"
    /// `ui.panel.config.matter.lock.events.sources.manual`
    public var lockEventsSourcesManual = "Manual"
    /// `ui.panel.config.matter.lock.events.sources.pin`
    public var lockEventsSourcesPin = "PIN"
    /// `ui.panel.config.matter.lock.events.sources.remote`
    public var lockEventsSourcesRemote = "Remote"
    /// `ui.panel.config.matter.lock.events.sources.auto`
    public var lockEventsSourcesAuto = "Auto"
    /// `ui.panel.config.matter.lock.events.no_events`
    public var lockEventsNoEvents = "No recent events"
    /// `ui.panel.config.matter.lock.errors.load_failed`
    public var lockErrorsLoadFailed = "Failed to load lock information"
    /// `ui.panel.config.matter.lock.errors.save_failed`
    public var lockErrorsSaveFailed = "Failed to save changes"
    /// `ui.panel.config.matter.lock.errors.not_supported`
    public var lockErrorsNotSupported = "This feature is not supported by your lock"
    /// `ui.panel.config.matter.lock.errors.no_user_management`
    public var lockErrorsNoUserManagement =
        "This lock does not support user management. Users and credentials cannot be managed here."
    /// `ui.panel.config.matter.lock.errors.pin_not_supported`
    public var lockErrorsPinNotSupported =
        "This lock does not support PIN codes. You can still view and manage existing users."
    /// `ui.panel.config.matter.lock.errors.no_credential_types_supported`
    public var lockErrorsNoCredentialTypesSupported =
        "This lock does not support any credential types that can be managed here. You can still "
            + "view existing users."
    /// `ui.panel.config.matter.lock.errors.learn_more`
    public var lockErrorsLearnMore = "Learn more about lock management"
    /// `ui.panel.config.matter.lock.errors.user_not_found`
    public var lockErrorsUserNotFound = "User not found"
    /// `ui.panel.config.matter.lock.errors.name_required`
    public var lockErrorsNameRequired = "Please enter a name for this user."
    /// `ui.panel.config.matter.lock.errors.pin_required`
    public var lockErrorsPinRequired = "Please enter a PIN code."
    /// `ui.panel.config.matter.lock.errors.pin_length`: "PIN code must be {min}-{max} digits."
    public var lockErrorsPinLength: (String, String) -> String = { min, max in
        "PIN code must be \(min)-\(max) digits."
    }
    /// `ui.panel.config.matter.lock.errors.pin_digits_only`
    public var lockErrorsPinDigitsOnly = "PIN code must contain only numbers."
    /// `ui.panel.config.matter.lock.errors.pin_placeholder`: "{min}-{max} digits"
    public var lockErrorsPinPlaceholder: (String, String) -> String = { min, max in
        "\(min)-\(max) digits"
    }
    /// `ui.panel.config.matter.lock.confirm_delete_user`
    public var lockConfirmDeleteUser: (String) -> String = { name in
        "Are you sure you want to delete user \(name)? All credentials for this user will also be "
            + "deleted."
    }
    /// `ui.panel.config.matter.lock.confirm_delete_credential`
    public var lockConfirmDeleteCredential = "Are you sure you want to delete this credential?"

    // MARK: `ui.dialogs.matter-add-device`

    /// `ui.dialogs.matter-add-device.add_device`
    public var addDeviceAddDevice = "Add device"
    /// `ui.dialogs.matter-add-device.add_device_failed`
    public var addDeviceAddDeviceFailed = "Failed to add the device"
    /// `ui.dialogs.matter-add-device.commissioning.header`
    public var addDeviceCommissioningHeader = "Add Matter device"
    /// `ui.dialogs.matter-add-device.commissioning.note`
    public var addDeviceCommissioningNote = "Adding the device, this may take a minute or two."
    /// `ui.dialogs.matter-add-device.main.header`
    public var addDeviceMainHeader = "Add Matter device"
    /// `ui.dialogs.matter-add-device.main.question`
    public var addDeviceMainQuestion = "Is your device already added to another Matter controller?"
    /// `ui.dialogs.matter-add-device.main.answer_new`
    public var addDeviceMainAnswerNew = "No. It’s new."
    /// `ui.dialogs.matter-add-device.main.answer_new_description`
    public var addDeviceMainAnswerNewDescription = "My device is brand new or factory reset."
    /// `ui.dialogs.matter-add-device.main.answer_existing`
    public var addDeviceMainAnswerExisting = "Yes. It’s already in use."
    /// `ui.dialogs.matter-add-device.main.answer_existing_description`
    public var addDeviceMainAnswerExistingDescription = "My device is connected to another controller."
    /// `ui.dialogs.matter-add-device.new.header`
    public var addDeviceNewHeader = "Add Matter device"
    /// `ui.dialogs.matter-add-device.new.note`
    public var addDeviceNewNote =
        "You need to use the Home Assistant Companion app on your mobile phone to add Matter devices."
    /// `ui.dialogs.matter-add-device.new.download_app`
    public var addDeviceNewDownloadApp =
        "Install it from the Google Play Store or the App Store if you don't have it. If you're already "
            + "using the iOS app, make sure your iPhone or iPad is running iOS 16 or newer."
    /// `ui.dialogs.matter-add-device.new.playstore`
    public var addDeviceNewPlaystore = "Get it on Google Play"
    /// `ui.dialogs.matter-add-device.new.appstore`
    public var addDeviceNewAppstore = "Download on the App Store"
    /// `ui.dialogs.matter-add-device.existing.header`
    public var addDeviceExistingHeader = "Add Matter device"
    /// `ui.dialogs.matter-add-device.existing.question`
    public var addDeviceExistingQuestion = "Which controller is it connected to?"
    /// `ui.dialogs.matter-add-device.existing.answer_google_home`
    public var addDeviceExistingAnswerGoogleHome = "Google Home"
    /// `ui.dialogs.matter-add-device.existing.answer_apple_home`
    public var addDeviceExistingAnswerAppleHome = "Apple Home"
    /// `ui.dialogs.matter-add-device.existing.answer_generic`
    public var addDeviceExistingAnswerGeneric = "Other controllers"
    /// `ui.dialogs.matter-add-device.google_home.header`
    public var addDeviceGoogleHomeHeader = "Share from Google Home"
    /// `ui.dialogs.matter-add-device.google_home.step_1`
    public var addDeviceGoogleHomeStep1 =
        "Find your device in the Google Home app. Tap the gear icon to open the device settings, "
            + "then tap on Device information."
    /// `ui.dialogs.matter-add-device.google_home.step_2`: "Tap {linked_matter_apps_services}."
    public var addDeviceGoogleHomeStep2: (String) -> String = { linkedMatterAppsServices in
        "Tap \(linkedMatterAppsServices)."
    }
    /// `ui.dialogs.matter-add-device.google_home.step_3`: "Tap {link_apps_services} and choose {home_assistant} from the list."
    public var addDeviceGoogleHomeStep3: (String, String) -> String = { linkAppsServices, homeAssistant in
        "Tap \(linkAppsServices) and choose \(homeAssistant) from the list."
    }
    /// `ui.dialogs.matter-add-device.google_home.linked_matter_apps_services`
    public var addDeviceGoogleHomeLinkedMatterAppsServices = "Linked Matter apps and services"
    /// `ui.dialogs.matter-add-device.google_home.link_apps_services`
    public var addDeviceGoogleHomeLinkAppsServices = "Link apps and services"
    /// `ui.dialogs.matter-add-device.google_home.no_home_assistant`
    public var addDeviceGoogleHomeNoHomeAssistant = "I can't find Home Assistant on the list"
    /// `ui.dialogs.matter-add-device.google_home.redirect`
    public var addDeviceGoogleHomeRedirect =
        "You are redirected to the Home Assistant app. Please follow the instructions."
    /// `ui.dialogs.matter-add-device.google_home_fallback.header`
    public var addDeviceGoogleHomeFallbackHeader = "Copy pairing code"
    /// `ui.dialogs.matter-add-device.google_home_fallback.step_1`
    public var addDeviceGoogleHomeFallbackStep1 =
        "Find your device in the Google Home app. Tap the gear icon to open the device settings, "
            + "then tap on Device information."
    /// `ui.dialogs.matter-add-device.google_home_fallback.step_2`: "Tap {linked_matter_apps_services}."
    public var addDeviceGoogleHomeFallbackStep2: (String) -> String = { linkedMatterAppsServices in
        "Tap \(linkedMatterAppsServices)."
    }
    /// `ui.dialogs.matter-add-device.google_home_fallback.step_3`: "Tap {link_apps_services} and choose {use_pairing_code} from the list"
    public var addDeviceGoogleHomeFallbackStep3: (String, String) -> String = { linkAppsServices, usePairingCode in
        "Tap \(linkAppsServices) and choose \(usePairingCode) from the list"
    }
    /// `ui.dialogs.matter-add-device.google_home_fallback.linked_matter_apps_services`
    public var addDeviceGoogleHomeFallbackLinkedMatterAppsServices = "Linked Matter apps and services"
    /// `ui.dialogs.matter-add-device.google_home_fallback.link_apps_services`
    public var addDeviceGoogleHomeFallbackLinkAppsServices = "Link apps and services"
    /// `ui.dialogs.matter-add-device.google_home_fallback.use_pairing_code`
    public var addDeviceGoogleHomeFallbackUsePairingCode = "Use Pairing Code"
    /// `ui.dialogs.matter-add-device.google_home_fallback.pairing_code`
    public var addDeviceGoogleHomeFallbackPairingCode = "Pairing code"
    /// `ui.dialogs.matter-add-device.google_home_fallback.code_instructions`
    public var addDeviceGoogleHomeFallbackCodeInstructions =
        "Paste the code you just received from the other controller."
    /// `ui.dialogs.matter-add-device.apple_home.header`
    public var addDeviceAppleHomeHeader = "Copy setup code"
    /// `ui.dialogs.matter-add-device.apple_home.step_1`: "Find your device in Apple Home and open {accessory_settings}."
    public var addDeviceAppleHomeStep1: (String) -> String = { accessorySettings in
        "Find your device in Apple Home and open \(accessorySettings)."
    }
    /// `ui.dialogs.matter-add-device.apple_home.step_2`: "Scroll all the way down and tap {turn_on_pairing_mode}."
    public var addDeviceAppleHomeStep2: (String) -> String = { turnOnPairingMode in
        "Scroll all the way down and tap \(turnOnPairingMode)."
    }
    /// `ui.dialogs.matter-add-device.apple_home.step_3`
    public var addDeviceAppleHomeStep3 = "You now see the setup code."
    /// `ui.dialogs.matter-add-device.apple_home.accessory_settings`
    public var addDeviceAppleHomeAccessorySettings = "Accessory Settings"
    /// `ui.dialogs.matter-add-device.apple_home.turn_on_pairing_mode`
    public var addDeviceAppleHomeTurnOnPairingMode = "Turn On Pairing Mode"
    /// `ui.dialogs.matter-add-device.apple_home.setup_code`
    public var addDeviceAppleHomeSetupCode = "Setup code"
    /// `ui.dialogs.matter-add-device.apple_home.code_instructions`
    public var addDeviceAppleHomeCodeInstructions = "Paste the code you just received from the other controller."
    /// `ui.dialogs.matter-add-device.generic.header`
    public var addDeviceGenericHeader = "Enter setup code"
    /// `ui.dialogs.matter-add-device.generic.code_instructions`
    public var addDeviceGenericCodeInstructions =
        "Search for the sharing mode in the app of your controller, and activate it. You will get "
            + "a setup code, enter that below."
    /// `ui.dialogs.matter-add-device.generic.setup_code`
    public var addDeviceGenericSetupCode = "Setup code"
    /// `ui.dialogs.matter-add-device.device_added.header`
    public var addDeviceDeviceAddedHeader = "Device added"
    /// `ui.dialogs.matter-add-device.device_added.finish`
    public var addDeviceDeviceAddedFinish = "Finish"
    /// `ui.dialogs.matter-add-device.device_added.skip`
    public var addDeviceDeviceAddedSkip = "Skip and finish"
    public init() {}
}
