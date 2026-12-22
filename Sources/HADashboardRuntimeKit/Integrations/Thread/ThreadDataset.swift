import Foundation

/// A Thread network the server keeps the credentials of (`ThreadDataSet`).
public struct ThreadDataset: Equatable, Identifiable, Sendable {
    public var channel: Int?
    public var created: String?
    public var datasetId: String
    public var extendedPanId: String
    public var networkName: String?
    public var panId: String?
    public var preferredBorderAgentId: String?
    public var preferredExtendedAddress: String?
    public var isPreferred: Bool
    public var source: String?

    public var id: String {
        datasetId
    }

    public init(
        datasetId: String,
        extendedPanId: String,
        networkName: String? = nil,
        channel: Int? = nil,
        panId: String? = nil,
        created: String? = nil,
        preferredBorderAgentId: String? = nil,
        preferredExtendedAddress: String? = nil,
        isPreferred: Bool = false,
        source: String? = nil
    ) {
        self.datasetId = datasetId
        self.extendedPanId = extendedPanId
        self.networkName = networkName
        self.channel = channel
        self.panId = panId
        self.created = created
        self.preferredBorderAgentId = preferredBorderAgentId
        self.preferredExtendedAddress = preferredExtendedAddress
        self.isPreferred = isPreferred
        self.source = source
    }

    public init?(value: HADashboardValue) {
        guard let datasetId = value["dataset_id"]?.stringValue else {
            return nil
        }
        self.init(
            datasetId: datasetId,
            extendedPanId: value["extended_pan_id"]?.stringValue ?? "",
            networkName: value["network_name"]?.stringValue,
            channel: value["channel"]?.intValue,
            panId: value["pan_id"]?.stringValue,
            created: value["created"]?.stringValue,
            preferredBorderAgentId: value["preferred_border_agent_id"]?.stringValue,
            preferredExtendedAddress: value["preferred_extended_address"]?.stringValue,
            isPreferred: value["preferred"]?.boolValue ?? false,
            source: value["source"]?.stringValue
        )
    }

    /// The datasets of a `thread/list_datasets` answer.
    public static func list(from value: HADashboardValue) -> [ThreadDataset] {
        (value["datasets"]?.arrayValue ?? []).compactMap(ThreadDataset.init(value:))
    }

    /// What the network is called where it has to be called something: its name, else its
    /// extended PAN id (`network_name || extended_pan_id`).
    public var displayName: String {
        networkName.flatMap { $0.isEmpty ? nil : $0 } ?? extendedPanId
    }

    /// Whether the phones can be given this network's credentials: a preferred border router is
    /// known, by its address or its border agent id.
    public var hasPreferredRouter: Bool {
        preferredExtendedAddress?.isEmpty == false || preferredBorderAgentId?.isEmpty == false
    }

    /// What the companion app is handed to keep the network's credentials in the phone's keychain
    /// (`thread/store_in_platform_keychain` on the external bus): not a server command.
    public func keychainPayload(tlv: String) -> HADashboardValue {
        // Built as a dictionary: a literal of the value's own would leave the nulls out.
        .object([
            "mac_extended_address": preferredExtendedAddress.map(HADashboardValue.string) ?? .null,
            "border_agent_id": preferredBorderAgentId.map(HADashboardValue.string) ?? .null,
            "active_operational_dataset": .string(tlv),
            "extended_pan_id": .string(extendedPanId),
        ])
    }
}
