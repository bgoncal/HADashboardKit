import Foundation

/// The words of the Zigbee panel, in English unless the host hands translations in through
/// ``DashboardIntegrationsStrings``. A value with arguments is a function of them, in the order
/// they first appear in the frontend's text.
///
/// The English is the frontend's (`src/translations/en.json`), key by key: a property is named
/// after its key.
public struct DashboardZHAStrings {
    // MARK: `ui.panel.config.zha`

    /// `ui.panel.config.zha.common.clusters`
    public var commonClusters = "Clusters"
    /// `ui.panel.config.zha.common.manufacturer_code_override`
    public var commonManufacturerCodeOverride = "Manufacturer code override"
    /// `ui.panel.config.zha.common.value`
    public var commonValue = "Value"
    /// `ui.panel.config.zha.configuration_page.status_title`
    public var configurationPageStatusTitle = "status"
    /// `ui.panel.config.zha.configuration_page.status_online`
    public var configurationPageStatusOnline = "Online"
    /// `ui.panel.config.zha.configuration_page.status_offline`
    public var configurationPageStatusOffline = "Offline"
    /// `ui.panel.config.zha.configuration_page.devices`: "{count} {count, plural,\n one {device}\n other {devices}\n}"
    public var configurationPageDevices: (Int) -> String = { count in
        "\(count) \((count == 1 ? "device" : "devices"))"
    }
    /// `ui.panel.config.zha.configuration_page.devices_offline`: "{count} offline"
    public var configurationPageDevicesOffline: (Int) -> String = { count in
        "\(count) offline"
    }
    /// `ui.panel.config.zha.configuration_page.device_count`: "{count} {count, plural,\n one {device}\n other {devices}\n}"
    public var configurationPageDeviceCount: (Int) -> String = { count in
        "\(count) \((count == 1 ? "device" : "devices"))"
    }
    /// `ui.panel.config.zha.configuration_page.entity_count`: "{count} {count, plural,\n one {entity}\n other {entities}\n}"
    public var configurationPageEntityCount: (Int) -> String = { count in
        "\(count) \((count == 1 ? "entity" : "entities"))"
    }
    /// `ui.panel.config.zha.configuration_page.group_count`: "{count} {count, plural,\n one {group}\n other {groups}\n}"
    public var configurationPageGroupCount: (Int) -> String = { count in
        "\(count) \((count == 1 ? "group" : "groups"))"
    }
    /// `ui.panel.config.zha.configuration_page.show_map`
    public var configurationPageShowMap = "Show map"
    /// `ui.panel.config.zha.configuration_page.update_button`
    public var configurationPageUpdateButton = "Update configuration"
    /// `ui.panel.config.zha.configuration_page.download_backup`
    public var configurationPageDownloadBackup = "Download backup"
    /// `ui.panel.config.zha.configuration_page.download_backup_description`
    public var configurationPageDownloadBackupDescription = "Save your Zigbee network configuration to a file"
    /// `ui.panel.config.zha.configuration_page.download_backup_action`
    public var configurationPageDownloadBackupAction = "Download"
    /// `ui.panel.config.zha.configuration_page.backup_failed`
    public var configurationPageBackupFailed = "Failed to create backup"
    /// `ui.panel.config.zha.configuration_page.backup_incomplete_title`
    public var configurationPageBackupIncompleteTitle = "Backup is incomplete"
    /// `ui.panel.config.zha.configuration_page.backup_incomplete_text`
    public var configurationPageBackupIncompleteText =
        "A backup has been created but it is incomplete and cannot be restored. This is a limitation "
            + "of your adapter's firmware."
    /// `ui.panel.config.zha.configuration_page.migrate_radio`
    public var configurationPageMigrateRadio = "Migrate adapter"
    /// `ui.panel.config.zha.configuration_page.migrate_radio_description`
    public var configurationPageMigrateRadioDescription = "Move your Zigbee network to a different adapter"
    /// `ui.panel.config.zha.configuration_page.migrate_radio_action`
    public var configurationPageMigrateRadioAction = "Migrate"
    /// `ui.panel.config.zha.configuration_page.group_members_assume_state_label`
    public var configurationPageGroupMembersAssumeStateLabel = "Assume state of group"
    /// `ui.panel.config.zha.configuration_page.enable_identify_on_join_label`
    public var configurationPageEnableIdentifyOnJoinLabel = "Identify on join"
    /// `ui.panel.config.zha.configuration_page.default_light_transition_label`
    public var configurationPageDefaultLightTransitionLabel = "Light transition time"
    /// `ui.panel.config.zha.configuration_page.enhanced_light_transition_label`
    public var configurationPageEnhancedLightTransitionLabel = "Smooth transition power-on"
    /// `ui.panel.config.zha.configuration_page.light_transitioning_flag_label`
    public var configurationPageLightTransitioningFlagLabel = "Prevent slider jumping during transitions"
    /// `ui.panel.config.zha.configuration_page.consider_unavailable_mains_label`
    public var configurationPageConsiderUnavailableMainsLabel = "Consider mains-powered devices unavailable after"
    /// `ui.panel.config.zha.configuration_page.consider_unavailable_battery_label`
    public var configurationPageConsiderUnavailableBatteryLabel = "Consider battery-powered devices unavailable after"
    /// `ui.panel.config.zha.configuration_page.enable_mains_startup_polling_label`
    public var configurationPageEnableMainsStartupPollingLabel = "Refresh mains-powered devices state on startup"
    /// `ui.panel.config.zha.configuration_page.my_network_title`
    public var configurationPageMyNetworkTitle = "My network"
    /// `ui.panel.config.zha.configuration_page.options_title`
    public var configurationPageOptionsTitle = "Options"
    /// `ui.panel.config.zha.configuration_page.options_description`
    public var configurationPageOptionsDescription = "Configure device behavior and network timeouts"
    /// `ui.panel.config.zha.configuration_page.network_info_title`
    public var configurationPageNetworkInfoTitle = "Network information"
    /// `ui.panel.config.zha.configuration_page.network_info_description`
    public var configurationPageNetworkInfoDescription = "View channel and coordinator details"
    /// `ui.panel.config.zha.configuration_page.network_health_title`
    public var configurationPageNetworkHealthTitle = "Network health"
    /// `ui.panel.config.zha.configuration_page.network_health_description`
    public var configurationPageNetworkHealthDescription = "Check signal strength and reachability of your devices"
    /// `ui.panel.config.zha.configuration_page.network_health_attention`
    public var configurationPageNetworkHealthAttention: (Int) -> String = { count in
        "\((count == 1 ? "\(count) device needs" : "\(count) devices need")) attention"
    }
    /// `ui.panel.config.zha.configuration_page.backup_restore_title`
    public var configurationPageBackupRestoreTitle = "Backup and restore"
    /// `ui.panel.config.zha.configuration_page.backup_restore_description_short`
    public var configurationPageBackupRestoreDescriptionShort = "Download or migrate your Zigbee network backup"
    /// `ui.panel.config.zha.configuration_page.backup_restore_description`
    public var configurationPageBackupRestoreDescription =
        "Back up or restore your Zigbee adapter. The backup only contains your network information."
    /// `ui.panel.config.zha.configuration_page.group_members_assume_state_description`
    public var configurationPageGroupMembersAssumeStateDescription =
        "The group entity state is optimistically based on the states of its members"
    /// `ui.panel.config.zha.configuration_page.enable_identify_on_join_description`
    public var configurationPageEnableIdentifyOnJoinDescription =
        "Show an identify effect on devices when they join the network"
    /// `ui.panel.config.zha.configuration_page.channel_description`
    public var configurationPageChannelDescription = "The Zigbee channel used by the network"
    /// `ui.panel.config.zha.configuration_page.default_light_transition_description`
    public var configurationPageDefaultLightTransitionDescription =
        "Default transition time for light changes in seconds"
    /// `ui.panel.config.zha.configuration_page.enhanced_light_transition_description`
    public var configurationPageEnhancedLightTransitionDescription =
        "Lights fade in directly to the chosen color or warmth, without briefly flashing the old setting"
    /// `ui.panel.config.zha.configuration_page.light_transitioning_flag_description`
    public var configurationPageLightTransitioningFlagDescription =
        "Keeps the brightness slider at the chosen level during light fades so it does not jump around"
    /// `ui.panel.config.zha.configuration_page.consider_unavailable_mains_description`
    public var configurationPageConsiderUnavailableMainsDescription =
        "How long to wait before showing a mains-powered device as unavailable when it stops responding"
    /// `ui.panel.config.zha.configuration_page.consider_unavailable_battery_description`
    public var configurationPageConsiderUnavailableBatteryDescription =
        "How long to wait before showing a battery-powered device as unavailable when it stops responding"
    /// `ui.panel.config.zha.configuration_page.enable_mains_startup_polling_description`
    public var configurationPageEnableMainsStartupPollingDescription =
        "Get the current state of mains-powered devices when Home Assistant starts"
    /// `ui.panel.config.zha.configuration_page.channel_label`
    public var configurationPageChannelLabel = "Channel"
    /// `ui.panel.config.zha.configuration_page.radio_type`
    public var configurationPageRadioType = "Radio type"
    /// `ui.panel.config.zha.configuration_page.serial_port`
    public var configurationPageSerialPort = "Serial port"
    /// `ui.panel.config.zha.configuration_page.baudrate`
    public var configurationPageBaudrate = "Baudrate"
    /// `ui.panel.config.zha.configuration_page.custom_seconds`
    public var configurationPageCustomSeconds = "Custom"
    /// `ui.panel.config.zha.configuration_page.timeout_30_min`: "30 minutes{default}"
    public var configurationPageTimeout30Min: (String) -> String = { defaultLabel in
        "30 minutes\(defaultLabel)"
    }
    /// `ui.panel.config.zha.configuration_page.timeout_1_hour`: "1 hour{default}"
    public var configurationPageTimeout1Hour: (String) -> String = { defaultLabel in
        "1 hour\(defaultLabel)"
    }
    /// `ui.panel.config.zha.configuration_page.timeout_2_hours`: "2 hours{default}"
    public var configurationPageTimeout2Hours: (String) -> String = { defaultLabel in
        "2 hours\(defaultLabel)"
    }
    /// `ui.panel.config.zha.configuration_page.timeout_6_hours`: "6 hours{default}"
    public var configurationPageTimeout6Hours: (String) -> String = { defaultLabel in
        "6 hours\(defaultLabel)"
    }
    /// `ui.panel.config.zha.configuration_page.timeout_12_hours`: "12 hours{default}"
    public var configurationPageTimeout12Hours: (String) -> String = { defaultLabel in
        "12 hours\(defaultLabel)"
    }
    /// `ui.panel.config.zha.configuration_page.timeout_24_hours`: "24 hours{default}"
    public var configurationPageTimeout24Hours: (String) -> String = { defaultLabel in
        "24 hours\(defaultLabel)"
    }
    /// `ui.panel.config.zha.configuration_page.timeout_default`
    public var configurationPageTimeoutDefault = "default"
    /// `ui.panel.config.zha.configuration_page.timeout_custom`
    public var configurationPageTimeoutCustom = "Custom"
    /// `ui.panel.config.zha.configuration_page.change_channel`
    public var configurationPageChangeChannel = "Change channel"
    /// `ui.panel.config.zha.configuration_page.channel_dialog.title`
    public var configurationPageChannelDialogTitle = "Multiprotocol app in use"
    /// `ui.panel.config.zha.configuration_page.channel_dialog.text`
    public var configurationPageChannelDialogText =
        "Zigbee and Thread share the same adapter and must use the same channel. Change the channel "
            + "of both networks by reconfiguring multiprotocol from the hardware menu."
    /// `ui.panel.config.zha.network_health.title`
    public var networkHealthTitle = "Network health"
    /// `ui.panel.config.zha.network_health.loading_error`
    public var networkHealthLoadingError = "Failed to load the device list"
    /// `ui.panel.config.zha.network_health.network_title`
    public var networkHealthNetworkTitle = "Your Zigbee network"
    /// `ui.panel.config.zha.network_health.snapshot`
    public var networkHealthSnapshot =
        "Snapshot of your Zigbee network. Signal strength changes often, so a single weak value is not a problem."
    /// `ui.panel.config.zha.network_health.signal_strong`: "{count} strong"
    public var networkHealthSignalStrong: (Int) -> String = { count in
        "\(count) strong"
    }
    /// `ui.panel.config.zha.network_health.signal_fair`: "{count} fair"
    public var networkHealthSignalFair: (Int) -> String = { count in
        "\(count) fair"
    }
    /// `ui.panel.config.zha.network_health.signal_weak`: "{count} weak"
    public var networkHealthSignalWeak: (Int) -> String = { count in
        "\(count) weak"
    }
    /// `ui.panel.config.zha.network_health.signal_offline`: "{count} offline"
    public var networkHealthSignalOffline: (Int) -> String = { count in
        "\(count) offline"
    }
    /// `ui.panel.config.zha.network_health.updated`: "Updated {relative_time}"
    public var networkHealthUpdated: (String) -> String = { relativeTime in
        "Updated \(relativeTime)"
    }
    /// `ui.panel.config.zha.network_health.lqi_value`: "LQI {lqi}"
    public var networkHealthLqiValue: (String) -> String = { lqi in
        "LQI \(lqi)"
    }
    /// `ui.panel.config.zha.network_health.attention_title`
    public var networkHealthAttentionTitle: (Int) -> String = { count in
        "\((count == 1 ? "\(count) device needs attention" : "\(count) devices need attention"))"
    }
    /// `ui.panel.config.zha.network_health.worth_a_look`
    public var networkHealthWorthALook = "Worth a look"
    /// `ui.panel.config.zha.network_health.no_devices`
    public var networkHealthNoDevices = "No devices"
    /// `ui.panel.config.zha.network_health.via_router`: "via {router}"
    public var networkHealthViaRouter: (String) -> String = { router in
        "via \(router)"
    }
    /// `ui.panel.config.zha.network_health.last_seen`: "last seen {time}"
    public var networkHealthLastSeen: (String) -> String = { time in
        "last seen \(time)"
    }
    /// `ui.panel.config.zha.network_health.joined`: "joined {time}"
    public var networkHealthJoined: (String) -> String = { time in
        "joined \(time)"
    }
    /// `ui.panel.config.zha.network_health.power_mains`
    public var networkHealthPowerMains = "mains"
    /// `ui.panel.config.zha.network_health.power_battery`
    public var networkHealthPowerBattery = "battery"
    /// `ui.panel.config.zha.network_health.offline`
    public var networkHealthOffline = "Offline"
    /// `ui.panel.config.zha.network_health.setup_unfinished`
    public var networkHealthSetupUnfinished = "Setup not finished"
    /// `ui.panel.config.zha.network_health.weak_signal`
    public var networkHealthWeakSignal = "Weak signal"
    /// `ui.panel.config.zha.network_health.weak_signal_count`
    public var networkHealthWeakSignalCount: (Int) -> String = { count in
        "\((count == 1 ? "\(count) device with a weak signal" : "\(count) devices with a weak signal"))"
    }
    /// `ui.panel.config.zha.network_health.weak_signal_advice`
    public var networkHealthWeakSignalAdvice = "Usually harmless. A mains-powered device in between helps."
    /// `ui.panel.config.zha.network_health.weak_signal_tip`
    public var networkHealthWeakSignalTip =
        "Usually harmless. A mains-powered device between a weak device and its router steadies the link."
    /// `ui.panel.config.zha.network_health.low_battery`
    public var networkHealthLowBattery = "Low battery"
    /// `ui.panel.config.zha.network_health.low_battery_count`
    public var networkHealthLowBatteryCount: (Int) -> String = { count in
        "\((count == 1 ? "\(count) device with a low battery" : "\(count) devices with a low battery"))"
    }
    /// `ui.panel.config.zha.network_health.low_battery_advice`
    public var networkHealthLowBatteryAdvice = "Replace the battery before the device goes offline."
    /// `ui.panel.config.zha.network_health.low_battery_tip`
    public var networkHealthLowBatteryTip = "Battery levels can drop suddenly. A weak signal drains them faster."
    /// `ui.panel.config.zha.network_health.show_map`
    public var networkHealthShowMap = "Show map"
    /// `ui.panel.config.zha.add_device_page.spinner`
    public var addDevicePageSpinner = "Waiting for Zigbee devices to join…"
    /// `ui.panel.config.zha.add_device_page.pairing_mode`
    public var addDevicePagePairingMode: (String) -> String = { documentationLink in
        "Make sure your devices are in pairing mode. Check the instructions of your device or \(documentationLink) "
            + "on how to do this."
    }
    /// `ui.panel.config.zha.add_device_page.pairing_mode_link`
    public var addDevicePagePairingModeLink = "the documentation"
    /// `ui.panel.config.zha.add_device_page.discovered_text`
    public var addDevicePageDiscoveredText = "Devices will show up here once they join."
    /// `ui.panel.config.zha.add_device_page.no_devices_found`
    public var addDevicePageNoDevicesFound =
        "No devices joined. Make sure they are in pairing mode and keep them awake while the network "
            + "is open for joining."
    /// `ui.panel.config.zha.add_device_page.search_again`
    public var addDevicePageSearchAgain = "Try again"
    /// `ui.panel.config.zha.device_page.heading`
    public var devicePageHeading = "Manage Zigbee device"
    /// `ui.panel.config.zha.device_page.information`
    public var devicePageInformation = "Device information"
    /// `ui.panel.config.zha.device_page.ieee`
    public var devicePageIeee = "IEEE"
    /// `ui.panel.config.zha.device_page.nwk`
    public var devicePageNwk = "NWK"
    /// `ui.panel.config.zha.device_page.src_id`
    public var devicePageSrcId = "Source ID"
    /// `ui.panel.config.zha.device_page.bindings_error`
    public var devicePageBindingsError = "Failed to load binding options"
    /// `ui.panel.config.zha.device_page.no_bindings`
    public var devicePageNoBindings = "No bindable devices or groups were found"
    /// `ui.panel.config.zha.device_page.not_found`
    public var devicePageNotFound = "Zigbee device not found"
    /// `ui.panel.config.zha.device_page.tabs.clusters`
    public var devicePageTabsClusters = "Clusters"
    /// `ui.panel.config.zha.device_page.tabs.bindings`
    public var devicePageTabsBindings = "Bindings"
    /// `ui.panel.config.zha.device_page.tabs.signature`
    public var devicePageTabsSignature = "Signature"
    /// `ui.panel.config.zha.device_page.tabs.neighbors`
    public var devicePageTabsNeighbors = "Neighbors"
    /// `ui.panel.config.zha.device_page.tab_descriptions.signature`
    public var devicePageTabDescriptionsSignature = "View the raw Zigbee signature for this device."
    /// `ui.panel.config.zha.device_page.tab_descriptions.neighbors`
    public var devicePageTabDescriptionsNeighbors = "View neighboring Zigbee devices reported by this device."
    /// `ui.panel.config.zha.add_device`
    public var addDevice = "Add device"
    /// `ui.panel.config.zha.clusters.header`
    public var clustersHeader = "Clusters"
    /// `ui.panel.config.zha.clusters.change_cluster`
    public var clustersChangeCluster = "Change cluster"
    /// `ui.panel.config.zha.clusters.cluster_description`: "Endpoint ID: {endpoint} · ID: {id} · Type: {type}"
    public var clustersClusterDescription: (String, String, String) -> String = { endpoint, id, type in
        "Endpoint ID: \(endpoint) · ID: \(id) · Type: \(type)"
    }
    /// `ui.panel.config.zha.clusters.load_failed`
    public var clustersLoadFailed = "Failed to load clusters"
    /// `ui.panel.config.zha.clusters.no_clusters`
    public var clustersNoClusters = "No clusters found"
    /// `ui.panel.config.zha.clusters.tabs.attributes`
    public var clustersTabsAttributes = "Attributes"
    /// `ui.panel.config.zha.clusters.tabs.commands`
    public var clustersTabsCommands = "Commands"
    /// `ui.panel.config.zha.cluster_attributes.header`
    public var clusterAttributesHeader = "Cluster attributes"
    /// `ui.panel.config.zha.cluster_attributes.introduction`
    public var clusterAttributesIntroduction = "View and edit cluster attributes."
    /// `ui.panel.config.zha.cluster_attributes.attributes_of_cluster`
    public var clusterAttributesAttributesOfCluster = "Attributes of the selected cluster"
    /// `ui.panel.config.zha.cluster_attributes.read_zigbee_attribute`
    public var clusterAttributesReadZigbeeAttribute = "Read attribute"
    /// `ui.panel.config.zha.cluster_attributes.write_zigbee_attribute`
    public var clusterAttributesWriteZigbeeAttribute = "Write attribute"
    /// `ui.panel.config.zha.cluster_commands.header`
    public var clusterCommandsHeader = "Cluster commands"
    /// `ui.panel.config.zha.cluster_commands.introduction`
    public var clusterCommandsIntroduction = "View and issue cluster commands."
    /// `ui.panel.config.zha.cluster_commands.commands_of_cluster`
    public var clusterCommandsCommandsOfCluster = "Commands of the selected cluster"
    /// `ui.panel.config.zha.cluster_commands.issue_zigbee_command`
    public var clusterCommandsIssueZigbeeCommand = "Issue Zigbee command"
    /// `ui.panel.config.zha.cluster_commands.help_command_dropdown`
    public var clusterCommandsHelpCommandDropdown = "Select a command to interact with."
    /// `ui.panel.config.zha.device_pairing_card.PAIRED`
    public var devicePairingCardPaired = "Device found"
    /// `ui.panel.config.zha.device_pairing_card.PAIRED_status_text`
    public var devicePairingCardPairedStatusText = "Starting interview"
    /// `ui.panel.config.zha.device_pairing_card.INTERVIEW_COMPLETE`
    public var devicePairingCardInterviewComplete = "Interview complete"
    /// `ui.panel.config.zha.device_pairing_card.INTERVIEW_COMPLETE_status_text`
    public var devicePairingCardInterviewCompleteStatusText = "Configuring"
    /// `ui.panel.config.zha.device_pairing_card.CONFIGURED`
    public var devicePairingCardConfigured = "Configuration complete"
    /// `ui.panel.config.zha.device_pairing_card.CONFIGURED_status_text`
    public var devicePairingCardConfiguredStatusText = "Initializing"
    /// `ui.panel.config.zha.device_pairing_card.INITIALIZED`
    public var devicePairingCardInitialized = "Initialization complete"
    /// `ui.panel.config.zha.device_pairing_card.INITIALIZED_status_text`
    public var devicePairingCardInitializedStatusText = "The device is ready to use"
    /// `ui.panel.config.zha.network.caption`
    public var networkCaption = "Zigbee"
    /// `ui.panel.config.zha.groups.add_group`
    public var groupsAddGroup = "Create group"
    /// `ui.panel.config.zha.groups.caption`
    public var groupsCaption = "Groups"
    /// `ui.panel.config.zha.groups.groups`
    public var groupsGroups = "Groups"
    /// `ui.panel.config.zha.groups.group_id`
    public var groupsGroupId = "Group ID"
    /// `ui.panel.config.zha.groups.members`
    public var groupsMembers = "Devices"
    /// `ui.panel.config.zha.groups.group_info`
    public var groupsGroupInfo = "Group information"
    /// `ui.panel.config.zha.groups.group_details`
    public var groupsGroupDetails = "Here are all the details for the selected Zigbee group."
    /// `ui.panel.config.zha.groups.group_not_found`
    public var groupsGroupNotFound = "Group not found!"
    /// `ui.panel.config.zha.groups.add_members`
    public var groupsAddMembers = "Add devices"
    /// `ui.panel.config.zha.groups.remove_members`
    public var groupsRemoveMembers = "Remove devices"
    /// `ui.panel.config.zha.groups.removing_members`
    public var groupsRemovingMembers = "Removing devices"
    /// `ui.panel.config.zha.groups.no_members`
    public var groupsNoMembers = "This group has no devices"
    /// `ui.panel.config.zha.groups.no_devices_found`
    public var groupsNoDevicesFound = "No devices found"
    /// `ui.panel.config.zha.groups.no_devices_to_add`
    public var groupsNoDevicesToAdd = "No devices to add"
    /// `ui.panel.config.zha.groups.no_entities`
    public var groupsNoEntities = "No entities"
    /// `ui.panel.config.zha.groups.entity_count`: "{count} entity"
    public var groupsEntityCount: (Int) -> String = { count in
        "\(count) entity"
    }
    /// `ui.panel.config.zha.groups.entity_count_plural`: "{count} entities"
    public var groupsEntityCountPlural: (Int) -> String = { count in
        "\(count) entities"
    }
    /// `ui.panel.config.zha.groups.open_device`
    public var groupsOpenDevice = "Open device"
    /// `ui.panel.config.zha.groups.create_group_details`
    public var groupsCreateGroupDetails = "Enter the required details to create a new Zigbee group"
    /// `ui.panel.config.zha.groups.group_name_placeholder`
    public var groupsGroupNamePlaceholder = "Group name"
    /// `ui.panel.config.zha.groups.group_id_placeholder`
    public var groupsGroupIdPlaceholder = "Group ID (optional)"
    /// `ui.panel.config.zha.groups.create_group`
    public var groupsCreateGroup = "Create group"
    /// `ui.panel.config.zha.groups.create`
    public var groupsCreate = "Create group"
    /// `ui.panel.config.zha.groups.creating_group`
    public var groupsCreatingGroup = "Creating group"
    /// `ui.panel.config.zha.groups.delete`
    public var groupsDelete = "Delete group"
    /// `ui.panel.config.zha.groups.endpoint`
    public var groupsEndpoint = "Endpoint"
    /// `ui.panel.config.zha.groups.associated_entities`
    public var groupsAssociatedEntities = "Associated entities"
    /// `ui.panel.config.zha.groups.no_associated_entities`
    public var groupsNoAssociatedEntities = "This endpoint has no associated entities"
    /// `ui.panel.config.zha.groups.load_failed`
    public var groupsLoadFailed = "An unknown error occurred while loading groups."
    /// `ui.panel.config.zha.visualization.header`
    public var visualizationHeader = "Zigbee visualization"
    /// `ui.panel.config.zha.visualization.caption`
    public var visualizationCaption = "Visualization"
    /// `ui.panel.config.zha.visualization.refresh_topology`
    public var visualizationRefreshTopology = "Refresh topology"
    /// `ui.panel.config.zha.visualization.device`
    public var visualizationDevice = "Device"
    /// `ui.panel.config.zha.visualization.device_type`
    public var visualizationDeviceType = "Device type"
    /// `ui.panel.config.zha.visualization.device_not_in_db`
    public var visualizationDeviceNotInDb = "Device is not in 'zigbee.db'"
    /// `ui.panel.config.zha.visualization.area`
    public var visualizationArea = "Area"
    /// `ui.panel.config.zha.visualization.coordinator`
    public var visualizationCoordinator = "Coordinator"
    /// `ui.panel.config.zha.visualization.router`
    public var visualizationRouter = "Router"
    /// `ui.panel.config.zha.visualization.end_device`
    public var visualizationEndDevice = "End device"
    /// `ui.panel.config.zha.visualization.green_power`
    public var visualizationGreenPower = "Green Power"
    /// `ui.panel.config.zha.visualization.offline`
    public var visualizationOffline = "Offline"
    /// `ui.panel.config.zha.visualization.unknown_parent`
    public var visualizationUnknownParent = "Unknown parent"
    /// `ui.panel.config.zha.device_binding.header`
    public var deviceBindingHeader = "Device binding"
    /// `ui.panel.config.zha.device_binding.introduction`
    public var deviceBindingIntroduction = "Bind this device to another Zigbee device or unbind it."
    /// `ui.panel.config.zha.device_binding.bind`
    public var deviceBindingBind = "Bind"
    /// `ui.panel.config.zha.device_binding.unbind`
    public var deviceBindingUnbind = "Unbind"
    /// `ui.panel.config.zha.device_binding.picker_label`
    public var deviceBindingPickerLabel = "Bindable devices"
    /// `ui.panel.config.zha.group_binding.header`
    public var groupBindingHeader = "Group binding"
    /// `ui.panel.config.zha.group_binding.introduction`
    public var groupBindingIntroduction = "Bind and unbind groups."
    /// `ui.panel.config.zha.group_binding.group_picker_label`
    public var groupBindingGroupPickerLabel = "Bindable groups"
    /// `ui.panel.config.zha.group_binding.group_picker_help`
    public var groupBindingGroupPickerHelp = "Select a group to issue a bind command."
    /// `ui.panel.config.zha.group_binding.cluster_selection_help`
    public var groupBindingClusterSelectionHelp = "Select clusters to bind to the selected group."
    /// `ui.panel.config.zha.group_binding.bind_button_label`
    public var groupBindingBindButtonLabel = "Bind group"
    /// `ui.panel.config.zha.group_binding.unbind_button_label`
    public var groupBindingUnbindButtonLabel = "Unbind group"
    /// `ui.panel.config.zha.group_binding.bind_button_help`
    public var groupBindingBindButtonHelp = "Bind the selected group to the selected device clusters."
    /// `ui.panel.config.zha.group_binding.unbind_button_help`
    public var groupBindingUnbindButtonHelp = "Unbind the selected group from the selected device clusters."
    /// `ui.panel.config.zha.neighbors.name`
    public var neighborsName = "Name"
    /// `ui.panel.config.zha.neighbors.lqi`
    public var neighborsLqi = "LQI"
    /// `ui.panel.config.zha.neighbors.relationship`
    public var neighborsRelationship = "Relationship"
    /// `ui.panel.config.zha.neighbors.depth`
    public var neighborsDepth = "Depth"
    /// `ui.panel.config.zha.neighbors.load_failed`
    public var neighborsLoadFailed = "Failed to load neighbors"
    /// `ui.panel.config.zha.neighbors.no_neighbors`
    public var neighborsNoNeighbors = "No neighbors found"
    /// `ui.panel.config.zha.change_channel_dialog.title`
    public var changeChannelDialogTitle = "Change Zigbee channel"
    /// `ui.panel.config.zha.change_channel_dialog.new_channel`
    public var changeChannelDialogNewChannel = "New channel"
    /// `ui.panel.config.zha.change_channel_dialog.change_channel`
    public var changeChannelDialogChangeChannel = "Change channel"
    /// `ui.panel.config.zha.change_channel_dialog.migration_warning_title`
    public var changeChannelDialogMigrationWarningTitle = "Experimental feature"
    /// `ui.panel.config.zha.change_channel_dialog.migration_warning`
    public var changeChannelDialogMigrationWarning =
        "Zigbee channel migration is experimental and depends on device support. Some devices may "
            + "not migrate. It can take up to an hour for all supported devices to update."
    /// `ui.panel.config.zha.change_channel_dialog.description`
    public var changeChannelDialogDescription =
        "Only change your Zigbee channel after reducing other 2.4 GHz interference, for example by "
            + "using a USB extension cable and keeping the coordinator away from USB 3.0 devices, SSDs, "
            + "and nearby Wi-Fi."
    /// `ui.panel.config.zha.change_channel_dialog.smart_explanation`
    public var changeChannelDialogSmartExplanation =
        "Once your setup is optimized, the Smart option is recommended. It scans all Zigbee channels "
            + "and selects the best one, but it only changes the channel once and does not switch automatically "
            + "later."
    /// `ui.panel.config.zha.change_channel_dialog.channel_has_been_changed`
    public var changeChannelDialogChannelHasBeenChanged = "Network channel has been changed"
    /// `ui.panel.config.zha.change_channel_dialog.devices_will_rejoin`
    public var changeChannelDialogDevicesWillRejoin =
        "Devices will re-join the network over time. This may take a few minutes."
    /// `ui.panel.config.zha.change_channel_dialog.channel_auto`
    public var changeChannelDialogChannelAuto = "Smart"

    // MARK: `ui.dialogs.zha_device_info`

    /// `ui.dialogs.zha_device_info.manuf`: "by {manufacturer}"
    public var deviceInfoManuf: (String) -> String = { manufacturer in
        "by \(manufacturer)"
    }
    /// `ui.dialogs.zha_device_info.no_area`
    public var deviceInfoNoArea = "No area"
    /// `ui.dialogs.zha_device_info.device_signature`
    public var deviceInfoDeviceSignature = "Zigbee device signature"
    /// `ui.dialogs.zha_device_info.device_children`
    public var deviceInfoDeviceChildren = "Zigbee device children"
    /// `ui.dialogs.zha_device_info.buttons.add`
    public var deviceInfoButtonsAdd = "Add devices via this device"
    /// `ui.dialogs.zha_device_info.buttons.remove`
    public var deviceInfoButtonsRemove = "Remove"
    /// `ui.dialogs.zha_device_info.buttons.manage`
    public var deviceInfoButtonsManage = "Manage Zigbee device"
    /// `ui.dialogs.zha_device_info.buttons.reconfigure`
    public var deviceInfoButtonsReconfigure = "Reconfigure"
    /// `ui.dialogs.zha_device_info.buttons.view_network`
    public var deviceInfoButtonsViewNetwork = "View network"
    /// `ui.dialogs.zha_device_info.services.reconfigure`
    public var deviceInfoServicesReconfigure =
        "Reconfigure ZHA device (heal device). Use this if you are having issues with the device. "
            + "If the device in question is a battery-powered device please ensure it is awake and accepting "
            + "commands when you use this action."
    /// `ui.dialogs.zha_device_info.services.updateDeviceName`
    public var deviceInfoServicesUpdateDeviceName = "Set a custom name for this device in the device registry."
    /// `ui.dialogs.zha_device_info.services.remove`
    public var deviceInfoServicesRemove = "Remove a device from the Zigbee network."
    /// `ui.dialogs.zha_device_info.services.zigbee_information`
    public var deviceInfoServicesZigbeeInformation = "View the Zigbee information for the device."
    /// `ui.dialogs.zha_device_info.confirmations.remove_title`
    public var deviceInfoConfirmationsRemoveTitle = "Remove device"
    /// `ui.dialogs.zha_device_info.confirmations.remove_text`
    public var deviceInfoConfirmationsRemoveText = "This device will be permanently removed from the Zigbee network."
    /// `ui.dialogs.zha_device_info.quirk`
    public var deviceInfoQuirk = "Quirk"
    /// `ui.dialogs.zha_device_info.last_seen`
    public var deviceInfoLastSeen = "Last seen"
    /// `ui.dialogs.zha_device_info.power_source`
    public var deviceInfoPowerSource = "Power source"
    /// `ui.dialogs.zha_device_info.unknown`
    public var deviceInfoUnknown = "Unknown"
    /// `ui.dialogs.zha_device_info.zha_device_card.device_name_placeholder`
    public var deviceInfoZhaDeviceCardDeviceNamePlaceholder = "Change device name"

    // MARK: `ui.dialogs.zha_reconfigure_device`

    /// `ui.dialogs.zha_reconfigure_device.heading`
    public var reconfigureHeading = "Reconfiguring device"
    /// `ui.dialogs.zha_reconfigure_device.configuring_alt`
    public var reconfigureConfiguringAlt = "Configuring"
    /// `ui.dialogs.zha_reconfigure_device.introduction`
    public var reconfigureIntroduction =
        "Reconfigure a device on your Zigbee network. Use this feature if your device is not functioning correctly."
    /// `ui.dialogs.zha_reconfigure_device.battery_device_warning`
    public var reconfigureBatteryDeviceWarning =
        "You will need to wake battery-powered devices before starting the reconfiguration process. "
            + "Refer to your device's manual for instructions on how to wake the device."
    /// `ui.dialogs.zha_reconfigure_device.run_in_background`
    public var reconfigureRunInBackground =
        "You can close this dialog and the reconfiguration will continue in the background."
    /// `ui.dialogs.zha_reconfigure_device.start_reconfiguration`
    public var reconfigureStartReconfiguration = "Start reconfiguration"
    /// `ui.dialogs.zha_reconfigure_device.in_progress`
    public var reconfigureInProgress = "The device is being reconfigured. This may take some time."
    /// `ui.dialogs.zha_reconfigure_device.configuration_failed`
    public var reconfigureConfigurationFailed =
        "The device reconfiguration failed. Additional information may be available in the logs."
    /// `ui.dialogs.zha_reconfigure_device.configuration_complete`
    public var reconfigureConfigurationComplete = "Device reconfiguration complete."
    /// `ui.dialogs.zha_reconfigure_device.button_show`
    public var reconfigureButtonShow = "Show details"
    /// `ui.dialogs.zha_reconfigure_device.button_hide`
    public var reconfigureButtonHide = "Hide details"
    /// `ui.dialogs.zha_reconfigure_device.cluster_header`
    public var reconfigureClusterHeader = "Cluster"
    /// `ui.dialogs.zha_reconfigure_device.bind_header`
    public var reconfigureBindHeader = "Binding"
    /// `ui.dialogs.zha_reconfigure_device.reporting_header`
    public var reconfigureReportingHeader = "Reporting"
    /// `ui.dialogs.zha_reconfigure_device.attribute`
    public var reconfigureAttribute = "Attribute"
    /// `ui.dialogs.zha_reconfigure_device.min_max_change`
    public var reconfigureMinMaxChange = "min/max/change"

    // MARK: `ui.panel.config.integrations.config_entry.state`

    /// `ui.panel.config.integrations.config_entry.state.loaded`
    public var entryStateLoaded = "Loaded"
    /// `ui.panel.config.integrations.config_entry.state.setup_error`
    public var entryStateSetupError = "Failed to set up"
    /// `ui.panel.config.integrations.config_entry.state.migration_error`
    public var entryStateMigrationError = "Migration error"
    /// `ui.panel.config.integrations.config_entry.state.setup_retry`
    public var entryStateSetupRetry = "Failed setup, will retry"
    /// `ui.panel.config.integrations.config_entry.state.not_loaded`
    public var entryStateNotLoaded = "Not loaded"
    /// `ui.panel.config.integrations.config_entry.state.failed_unload`
    public var entryStateFailedUnload = "Failed to unload"
    /// `ui.panel.config.integrations.config_entry.state.setup_in_progress`
    public var entryStateSetupInProgress = "Initializing"
    /// `ui.panel.config.integrations.config_entry.state.unload_in_progress`
    public var entryStateUnloadInProgress = "Unloading"
    public init() {}
}
