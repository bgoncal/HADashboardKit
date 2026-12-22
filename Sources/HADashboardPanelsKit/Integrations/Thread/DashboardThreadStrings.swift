import Foundation

/// The words of the Thread panel, in English unless the host hands translations in through
/// ``DashboardIntegrationsStrings``. A value with arguments is a function of them, in the order
/// they first appear in the frontend's text.
///
/// The English is the frontend's (`src/translations/en.json`), key by key: a property is named
/// after its key.
public struct DashboardThreadStrings {
    // MARK: `ui.panel.config.thread`

    /// `ui.panel.config.thread.other_networks`
    public var otherNetworks = "Other networks"
    /// `ui.panel.config.thread.my_network`
    public var myNetwork = "Preferred network"
    /// `ui.panel.config.thread.no_preferred_network`
    public var noPreferredNetwork = "You don't have a preferred network yet."
    /// `ui.panel.config.thread.more_info`
    public var moreInfo = "More information"
    /// `ui.panel.config.thread.add_open_thread_border_router`
    public var addOpenThreadBorderRouter = "Add an OpenThread border router"
    /// `ui.panel.config.thread.reset_border_router`
    public var resetBorderRouter = "Reset border router"
    /// `ui.panel.config.thread.add_to_my_network`
    public var addToMyNetwork = "Add to preferred network"
    /// `ui.panel.config.thread.default_router_not_found`
    public var defaultRouterNotFound =
        "The border router used for Android + iOS credentials for this network could not be found."
    /// `ui.panel.config.thread.default_router`
    public var defaultRouter = "Used for Android + iOS credentials"
    /// `ui.panel.config.thread.set_default_router`
    public var setDefaultRouter = "Use router for Android + iOS credentials"
    /// `ui.panel.config.thread.no_routers_otbr_network`
    public var noRoutersOtbrNetwork =
        "No border routers were found. Check your border router is configured correctly or reset "
            + "it to factory settings."
    /// `ui.panel.config.thread.add_dataset_from_tlv`
    public var addDatasetFromTlv = "Add dataset from TLV"
    /// `ui.panel.config.thread.add_dataset`
    public var addDataset = "Add Thread dataset"
    /// `ui.panel.config.thread.add_dataset_label`
    public var addDatasetLabel = "Operational dataset TLV"
    /// `ui.panel.config.thread.add_dataset_button`
    public var addDatasetButton = "Add dataset"
    /// `ui.panel.config.thread.confirm_reset_border_router`
    public var confirmResetBorderRouter = "Reset border router?"
    /// `ui.panel.config.thread.confirm_reset_border_router_text`
    public var confirmResetBorderRouterText =
        "Home Assistant will create a new Thread network. Any devices that are currently joined on "
            + "this Home Assistant Thread network will need to be re-joined."
    /// `ui.panel.config.thread.confirm_set_dataset_border_router`
    public var confirmSetDatasetBorderRouter = "Reconfigure border router?"
    /// `ui.panel.config.thread.confirm_set_dataset_border_router_text`
    public var confirmSetDatasetBorderRouterText =
        "Home Assistant will join an existing Thread network. Any devices that are currently joined "
            + "on this Home Assistant Thread network will need to be re-joined."
    /// `ui.panel.config.thread.otbr_config_failed`
    public var otbrConfigFailed = "Failed to configure the border router"
    /// `ui.panel.config.thread.confirm_delete_dataset`: "Delete {name} dataset?"
    public var confirmDeleteDataset: (String) -> String = { name in
        "Delete \(name) dataset?"
    }
    /// `ui.panel.config.thread.confirm_delete_dataset_text`
    public var confirmDeleteDatasetText = "This network will be removed from Home Assistant."
    /// `ui.panel.config.thread.no_border_routers`
    public var noBorderRouters = "No border routers found"
    /// `ui.panel.config.thread.no_preferred_router`
    public var noPreferredRouter = "No preferred border router defined"
    /// `ui.panel.config.thread.border_routers`: "{count} border {count, plural,\n  one {router}\n  other {routers}\n}"
    public var borderRouters: (Int) -> String = { count in
        "\(count) border \((count == 1 ? "router" : "routers"))"
    }
    /// `ui.panel.config.thread.managed_by_home_assistant`
    public var managedByHomeAssistant = "Managed by Home Assistant"
    /// `ui.panel.config.thread.operational_dataset`
    public var operationalDataset = "Operational dataset"
    /// `ui.panel.config.thread.change_channel`
    public var changeChannel = "Change channel"
    /// `ui.panel.config.thread.change_channel_initiated_title`
    public var changeChannelInitiatedTitle = "Channel change in progress"
    /// `ui.panel.config.thread.change_channel_initiated_text`
    public var changeChannelInitiatedText: (Int) -> String = { delay in
        "The channel change has been initiated and will complete in \(delay) \((delay == 1 ? "minute" : "minutes"))."
    }
    /// `ui.panel.config.thread.change_channel_invalid`
    public var changeChannelInvalid = "Invalid channel"
    /// `ui.panel.config.thread.change_channel_label`
    public var changeChannelLabel = "Channel"
    /// `ui.panel.config.thread.change_channel_multiprotocol_enabled_title`
    public var changeChannelMultiprotocolEnabledTitle = "The Thread adapter has multiprotocol enabled"
    /// `ui.panel.config.thread.change_channel_multiprotocol_enabled_text`
    public var changeChannelMultiprotocolEnabledText =
        "To change channel when the Thread adapter has multiprotocol enabled, please use the hardware "
            + "settings menu."
    /// `ui.panel.config.thread.change_channel_range`
    public var changeChannelRange = "Channel must be in the range 11 to 26"
    /// `ui.panel.config.thread.change_channel_text`
    public var changeChannelText =
        "Initiating a channel change for your Home Assistant Thread network should be performed with "
            + "caution. Some Thread devices may not migrate to the new channel automatically and, if the "
            + "new channel is congested, your Thread devices may become intermittently unavailable. Some "
            + "devices may need to be manually re-joined to your Thread network before they show in Home "
            + "Assistant again. This action cannot be reversed (without performing another channel change)."
    /// `ui.panel.config.thread.network_info.title`
    public var networkInfoTitle = "Network information"
    /// `ui.panel.config.thread.network_info.description`
    public var networkInfoDescription = "View channel and dataset details"
    /// `ui.panel.config.thread.network_info.nav_label`: "Network information for {name}"
    public var networkInfoNavLabel: (String) -> String = { name in
        "Network information for \(name)"
    }
    /// `ui.panel.config.thread.network_info.network_name`
    public var networkInfoNetworkName = "Network name"
    /// `ui.panel.config.thread.network_info.channel`
    public var networkInfoChannel = "Channel"
    /// `ui.panel.config.thread.network_info.pan_id`
    public var networkInfoPanId = "PAN ID"
    /// `ui.panel.config.thread.network_info.extended_pan_id`
    public var networkInfoExtendedPanId = "Extended PAN ID"
    /// `ui.panel.config.thread.network_info.dataset_id`
    public var networkInfoDatasetId = "Dataset ID"
    /// `ui.panel.config.thread.network_info.otbr_url`
    public var networkInfoOtbrUrl = "OpenThread border router URL"
    /// `ui.panel.config.thread.network_info.active_dataset_tlvs`
    public var networkInfoActiveDatasetTlvs = "Active dataset TLVs"
    /// `ui.panel.config.thread.network_info.loading_otbr`
    public var networkInfoLoadingOtbr = "Loading border router details…"
    /// `ui.panel.config.thread.network_info.not_found`
    public var networkInfoNotFound = "Network not found"
    /// `ui.panel.config.thread.thread_network_delete_credentials`
    public var threadNetworkDeleteCredentials = "Delete Thread network credentials"
    /// `ui.panel.config.thread.thread_network_send_credentials_ha`
    public var threadNetworkSendCredentialsHa = "Send credentials to Home Assistant"
    /// `ui.panel.config.thread.thread_network_send_credentials_ha_description`
    public var threadNetworkSendCredentialsHaDescription =
        "Import Thread network credentials from your phone to Home Assistant. Use this if you already "
            + "have a Thread network set up through another platform, like Apple Home or Google Home."
    /// `ui.panel.config.thread.thread_network_send_credentials_phone`
    public var threadNetworkSendCredentialsPhone = "Send credentials to phone"
    /// `ui.panel.config.thread.thread_network_send_credentials_phone_description`
    public var threadNetworkSendCredentialsPhoneDescription =
        "Share your Thread network credentials with your phone, allowing it to directly commission "
            + "new Thread devices onto your network."
    /// `ui.panel.config.thread.thread_network_make_preferred`
    public var threadNetworkMakePreferred = "Make preferred network"
    public init() {}
}
