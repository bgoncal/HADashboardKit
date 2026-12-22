import Foundation

/// The words of the MQTT panel, in English unless the host hands translations in through
/// ``DashboardIntegrationsStrings``. A value with arguments is a function of them, in the order
/// they first appear in the frontend's text.
///
/// The English is the frontend's (`src/translations/en.json`), key by key: a property is named
/// after its key.
public struct DashboardMQTTStrings {
    // MARK: `ui.panel.config.mqtt`

    /// `ui.panel.config.mqtt.title`
    public var title = "MQTT"
    /// `ui.panel.config.mqtt.option_flow`
    public var optionFlow = "MQTT options"
    /// `ui.panel.config.mqtt.option_flow_description`
    public var optionFlowDescription = "Set discovery options"
    /// `ui.panel.config.mqtt.config_flow`
    public var configFlow = "Connection"
    /// `ui.panel.config.mqtt.config_flow_description`
    public var configFlowDescription = "Broker connection settings"
    /// `ui.panel.config.mqtt.not_configured_title`
    public var notConfiguredTitle = "MQTT is not set up"
    /// `ui.panel.config.mqtt.not_configured_description`
    public var notConfiguredDescription =
        "Connect Home Assistant to an MQTT broker to publish and listen to messages."
    /// `ui.panel.config.mqtt.set_up`
    public var setUp = "Set up MQTT"
    /// `ui.panel.config.mqtt.status_online`
    public var statusOnline = "Online"
    /// `ui.panel.config.mqtt.status_offline`
    public var statusOffline = "Offline"
    /// `ui.panel.config.mqtt.my_network_title`
    public var myNetworkTitle = "My network"
    /// `ui.panel.config.mqtt.show_map`
    public var showMap = "Show map"
    /// `ui.panel.config.mqtt.devices`: "{count, plural,\n  one {# device}\n  other {# devices}\n}"
    public var devices: (Int) -> String = { count in
        "\((count == 1 ? "\(count) device" : "\(count) devices"))"
    }
    /// `ui.panel.config.mqtt.device_count`: "{count, plural,\n  one {# device}\n  other {# devices}\n}"
    public var deviceCount: (Int) -> String = { count in
        "\((count == 1 ? "\(count) device" : "\(count) devices"))"
    }
    /// `ui.panel.config.mqtt.entity_count`: "{count, plural,\n  one {# entity}\n  other {# entities}\n}"
    public var entityCount: (Int) -> String = { count in
        "\((count == 1 ? "\(count) entity" : "\(count) entities"))"
    }
    /// `ui.panel.config.mqtt.visualization.header`
    public var visualizationHeader = "MQTT map"
    /// `ui.panel.config.mqtt.visualization.toggle_tree_layout`
    public var visualizationToggleTreeLayout = "Tree view"
    /// `ui.panel.config.mqtt.visualization.show_more_info`
    public var visualizationShowMoreInfo = "Show more info"
    /// `ui.panel.config.mqtt.visualization.go_to_device`
    public var visualizationGoToDevice = "Go to device"
    /// `ui.panel.config.mqtt.visualization.show_config`
    public var visualizationShowConfig = "Show configuration"
    /// `ui.panel.config.mqtt.visualization.not_loaded`
    public var visualizationNotLoaded = "MQTT is not loaded."
    /// `ui.panel.config.mqtt.visualization.not_supported`
    public var visualizationNotSupported = "This version of Home Assistant does not support the MQTT map yet."
    /// `ui.panel.config.mqtt.visualization.broker`
    public var visualizationBroker = "Broker"
    /// `ui.panel.config.mqtt.visualization.connected`
    public var visualizationConnected = "Connected"
    /// `ui.panel.config.mqtt.visualization.disconnected`
    public var visualizationDisconnected = "Disconnected"
    /// `ui.panel.config.mqtt.visualization.source`
    public var visualizationSource = "Source"
    /// `ui.panel.config.mqtt.visualization.source_yaml`
    public var visualizationSourceYaml = "YAML"
    /// `ui.panel.config.mqtt.visualization.source_discovery`
    public var visualizationSourceDiscovery = "Other discovered"
    /// `ui.panel.config.mqtt.visualization.source_subentries`
    public var visualizationSourceSubentries = "Added in the UI"
    /// `ui.panel.config.mqtt.visualization.device`
    public var visualizationDevice = "Device"
    /// `ui.panel.config.mqtt.visualization.child_device`
    public var visualizationChildDevice = "Child device"
    /// `ui.panel.config.mqtt.visualization.no_linked_device`
    public var visualizationNoLinkedDevice = "No linked device"
    /// `ui.panel.config.mqtt.visualization.entity`
    public var visualizationEntity = "Entity"
    /// `ui.panel.config.mqtt.visualization.artifact_device_trigger`
    public var visualizationArtifactDeviceTrigger = "Device trigger"
    /// `ui.panel.config.mqtt.visualization.artifact_tag`
    public var visualizationArtifactTag = "Tag"
    /// `ui.panel.config.mqtt.visualization.subscribe_topic`
    public var visualizationSubscribeTopic = "Subscribed topic"
    /// `ui.panel.config.mqtt.visualization.publish_topic`
    public var visualizationPublishTopic = "Published topic"
    /// `ui.panel.config.mqtt.visualization.unavailable`
    public var visualizationUnavailable = "Unavailable"
    /// `ui.panel.config.mqtt.visualization.version`
    public var visualizationVersion = "Version"
    /// `ui.panel.config.mqtt.visualization.topic_count`: "{count, plural,\n  one {# topic}\n  other {# topics}\n}"
    public var visualizationTopicCount: (Int) -> String = { count in
        "\((count == 1 ? "\(count) topic" : "\(count) topics"))"
    }
    /// `ui.panel.config.mqtt.visualization.select_topic`
    public var visualizationSelectTopic = "Select to show live messages"
    /// `ui.panel.config.mqtt.visualization.state`
    public var visualizationState = "State"
    /// `ui.panel.config.mqtt.visualization.node_id`
    public var visualizationNodeId = "Node ID"
    /// `ui.panel.config.mqtt.visualization.last_received`
    public var visualizationLastReceived = "Last received"
    /// `ui.panel.config.mqtt.visualization.last_sent`
    public var visualizationLastSent = "Last sent"
    /// `ui.panel.config.mqtt.visualization.config_view.discovery_topic`
    public var visualizationConfigViewDiscoveryTopic = "Discovery topic"
    /// `ui.panel.config.mqtt.visualization.config_view.device_discovery_topic`
    public var visualizationConfigViewDeviceDiscoveryTopic = "Device discovery topic"
    /// `ui.panel.config.mqtt.visualization.config_view.origin`
    public var visualizationConfigViewOrigin = "Origin"
    /// `ui.panel.config.mqtt.visualization.config_view.support`
    public var visualizationConfigViewSupport = "Support"
    /// `ui.panel.config.mqtt.visualization.config_view.show_as_yaml`
    public var visualizationConfigViewShowAsYaml = "Show as YAML"
    /// `ui.panel.config.mqtt.visualization.config_view.copy_config`
    public var visualizationConfigViewCopyConfig = "Copy configuration"
    /// `ui.panel.config.mqtt.visualization.config_view.device_config`
    public var visualizationConfigViewDeviceConfig = "Device configuration"
    /// `ui.panel.config.mqtt.visualization.config_view.device_discovery_payload`
    public var visualizationConfigViewDeviceDiscoveryPayload = "Device discovery payload"
    /// `ui.panel.config.mqtt.visualization.config_view.discovery_payload`
    public var visualizationConfigViewDiscoveryPayload = "Discovery payload"
    /// `ui.panel.config.mqtt.visualization.config_view.entity_config`
    public var visualizationConfigViewEntityConfig = "Entity configuration"
    /// `ui.panel.config.mqtt.visualization.config_view.copy_discovery_topic`
    public var visualizationConfigViewCopyDiscoveryTopic = "Copy discovery topic"
    /// `ui.panel.config.mqtt.visualization.config_view.no_config`
    public var visualizationConfigViewNoConfig = "There is no known configuration for this item."
    /// `ui.panel.config.mqtt.visualization.config_view.no_unique_id`
    public var visualizationConfigViewNoUniqueId =
        "The configuration cannot be shown, because this entity has no unique_id in YAML."
    /// `ui.panel.config.mqtt.visualization.config_view.yaml_device`
    public var visualizationConfigViewYamlDevice = "This device is set up in the YAML configuration of its entities."
    /// `ui.panel.config.mqtt.visualization.config_view.subentry_device`
    public var visualizationConfigViewSubentryDevice = "This device was added in the UI."
    /// `ui.panel.config.mqtt.visualization.config_view.reconfigure_subentry`
    public var visualizationConfigViewReconfigureSubentry = "Reconfigure device"
    /// `ui.panel.config.mqtt.visualization.config_view.load_failed`
    public var visualizationConfigViewLoadFailed = "The configuration could not be loaded."
    /// `ui.panel.config.mqtt.visualization.topic_view.listening`: "Listening at QoS {qos}"
    public var visualizationTopicViewListening: (String) -> String = { qos in
        "Listening at QoS \(qos)"
    }
    /// `ui.panel.config.mqtt.visualization.topic_view.qos`: "QoS {qos}"
    public var visualizationTopicViewQos: (String) -> String = { qos in
        "QoS \(qos)"
    }
    /// `ui.panel.config.mqtt.visualization.topic_view.not_listening`
    public var visualizationTopicViewNotListening = "Not listening"
    /// `ui.panel.config.mqtt.visualization.topic_view.live`
    public var visualizationTopicViewLive = "Live"
    /// `ui.panel.config.mqtt.visualization.topic_view.messages`: "{count, plural,\n  one {# message}\n  other {# messages}\n}"
    public var visualizationTopicViewMessages: (Int) -> String = { count in
        "\((count == 1 ? "\(count) message" : "\(count) messages"))"
    }
    /// `ui.panel.config.mqtt.visualization.topic_view.no_messages`
    public var visualizationTopicViewNoMessages = "No messages received yet. New messages show up here live."
    /// `ui.panel.config.mqtt.visualization.topic_view.no_messages_sent`
    public var visualizationTopicViewNoMessagesSent = "No messages sent yet. New messages show up here live."
    /// `ui.panel.config.mqtt.visualization.topic_view.retained`
    public var visualizationTopicViewRetained = "Retained"
    /// `ui.panel.config.mqtt.visualization.topic_view.payload`
    public var visualizationTopicViewPayload = "Payload"
    /// `ui.panel.config.mqtt.visualization.topic_view.pretty_print`
    public var visualizationTopicViewPrettyPrint = "Format JSON"
    /// `ui.panel.config.mqtt.visualization.topic_view.copy_payload`
    public var visualizationTopicViewCopyPayload = "Copy payload"
    /// `ui.panel.config.mqtt.visualization.topic_view.changes`
    public var visualizationTopicViewChanges = "Changes from the previous message"
    /// `ui.panel.config.mqtt.visualization.topic_view.no_previous`
    public var visualizationTopicViewNoPrevious = "There is no previous message to compare with."
    /// `ui.panel.config.mqtt.visualization.topic_view.unchanged`
    public var visualizationTopicViewUnchanged = "The payload did not change."
    /// `ui.panel.config.mqtt.visualization.topic_view.change_added`
    public var visualizationTopicViewChangeAdded = "Added"
    /// `ui.panel.config.mqtt.visualization.topic_view.change_removed`
    public var visualizationTopicViewChangeRemoved = "Removed"
    /// `ui.panel.config.mqtt.visualization.topic_view.change_changed`
    public var visualizationTopicViewChangeChanged = "Changed"
    /// `ui.panel.config.mqtt.visualization.topic_view.change_previous`
    public var visualizationTopicViewChangePrevious = "Previous"
    /// `ui.panel.config.mqtt.visualization.topic_view.change_current`
    public var visualizationTopicViewChangeCurrent = "Current"
    /// `ui.panel.config.mqtt.description_publish`
    public var descriptionPublish = "Publish a packet"
    /// `ui.panel.config.mqtt.topic`
    public var topic = "Topic"
    /// `ui.panel.config.mqtt.payload`
    public var payload = "Payload (template allowed)"
    /// `ui.panel.config.mqtt.publish`
    public var publish = "Publish"
    /// `ui.panel.config.mqtt.description_listen`
    public var descriptionListen = "Listen to a topic"
    /// `ui.panel.config.mqtt.json_formatting`
    public var jsonFormatting = "Format JSON content"
    /// `ui.panel.config.mqtt.listening_to`
    public var listeningTo = "Listening to"
    /// `ui.panel.config.mqtt.subscribe_to`
    public var subscribeTo = "Topic to subscribe to"
    /// `ui.panel.config.mqtt.start_listening`
    public var startListening = "Start listening"
    /// `ui.panel.config.mqtt.stop_listening`
    public var stopListening = "Stop listening"
    /// `ui.panel.config.mqtt.message_received`: "Message {id} received on {topic} at {time}:"
    public var messageReceived: (String, String, String) -> String = { id, topic, time in
        "Message \(id) received on \(topic) at \(time):"
    }
    /// `ui.panel.config.mqtt.qos`
    public var qos = "QoS"
    /// `ui.panel.config.mqtt.retain`
    public var retain = "Retain"

    // MARK: `ui.dialogs.mqtt_device_debug_info`

    /// `ui.dialogs.mqtt_device_debug_info.title`: "{device} debug info"
    public var debugInfoTitle: (String) -> String = { device in
        "\(device) debug info"
    }
    /// `ui.dialogs.mqtt_device_debug_info.deserialize`
    public var debugInfoDeserialize = "Attempt to parse MQTT messages as JSON"
    /// `ui.dialogs.mqtt_device_debug_info.entities`
    public var debugInfoEntities = "Entities"
    /// `ui.dialogs.mqtt_device_debug_info.no_entity_debug_info`
    public var debugInfoNoEntityDebugInfo = "No entity debug info"
    /// `ui.dialogs.mqtt_device_debug_info.no_trigger_debug_info`
    public var debugInfoNoTriggerDebugInfo = "No trigger debug info"
    /// `ui.dialogs.mqtt_device_debug_info.payload_display`
    public var debugInfoPayloadDisplay = "Payload display"
    /// `ui.dialogs.mqtt_device_debug_info.recent_messages`
    public var debugInfoRecentMessages: (Int) -> String = { n in
        "\(n) most recently received \((n == 1 ? "message" : "messages"))"
    }
    /// `ui.dialogs.mqtt_device_debug_info.recent_tx_messages`
    public var debugInfoRecentTxMessages: (Int) -> String = { n in
        "\(n) most recently transmitted \((n == 1 ? "message" : "messages"))"
    }
    /// `ui.dialogs.mqtt_device_debug_info.show_as_yaml`
    public var debugInfoShowAsYaml = "Show as YAML"
    /// `ui.dialogs.mqtt_device_debug_info.triggers`
    public var debugInfoTriggers = "Triggers"
    public init() {}
}
