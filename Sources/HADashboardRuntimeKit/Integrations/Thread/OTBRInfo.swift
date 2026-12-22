import Foundation

/// An OpenThread border router Home Assistant manages, from `otbr/info` (`OTBRInfo`).
public struct OTBRInfo: Equatable, Sendable {
    public var activeDatasetTLVs: String?
    public var borderAgentId: String?
    public var channel: Int?
    public var extendedAddress: String
    public var extendedPanId: String?
    public var url: String?

    public init(
        extendedAddress: String,
        extendedPanId: String? = nil,
        channel: Int? = nil,
        borderAgentId: String? = nil,
        url: String? = nil,
        activeDatasetTLVs: String? = nil
    ) {
        self.extendedAddress = extendedAddress
        self.extendedPanId = extendedPanId
        self.channel = channel
        self.borderAgentId = borderAgentId
        self.url = url
        self.activeDatasetTLVs = activeDatasetTLVs
    }

    public init(value: HADashboardValue, extendedAddress: String) {
        self.init(
            extendedAddress: value["extended_address"]?.stringValue ?? extendedAddress,
            extendedPanId: value["extended_pan_id"]?.stringValue,
            channel: value["channel"]?.intValue,
            borderAgentId: value["border_agent_id"]?.stringValue,
            url: value["url"]?.stringValue,
            activeDatasetTLVs: value["active_dataset_tlvs"]?.stringValue
        )
    }

    /// The border routers of an `otbr/info` answer, by extended address (`OTBRInfoDict`).
    public static func dictionary(from value: HADashboardValue) -> [String: OTBRInfo] {
        (value.objectValue ?? [:]).reduce(into: [:]) { routers, pair in
            routers[pair.key] = OTBRInfo(value: pair.value, extendedAddress: pair.key)
        }
    }

    /// The border router that is on a dataset's network (`findOTBRInfoForDataset`): the dataset's
    /// preferred router when it is on that network, else any that is; the lowest address first, so
    /// the choice is the same each time.
    public static func find(in routers: [String: OTBRInfo]?, for dataset: ThreadDataset) -> OTBRInfo? {
        guard let routers else {
            return nil
        }
        if let address = dataset.preferredExtendedAddress, !address.isEmpty, let preferred = routers[address],
           preferred.extendedPanId == dataset.extendedPanId {
            return preferred
        }
        return routers.sorted { $0.key < $1.key }.map(\.value).first { $0.extendedPanId == dataset.extendedPanId }
    }

    /// The channels a Thread network can be on.
    public static let channels = 11 ... 26

    /// The channel written in the change-channel prompt, when it is one the network can be on
    /// (`parseInt`, then 11 to 26).
    public static func channel(from text: String) -> Int? {
        let digits = text.trimmingCharacters(in: .whitespaces).prefix { $0.isASCII && $0.isNumber }
        guard let channel = Int(digits), channels.contains(channel) else {
            return nil
        }
        return channel
    }

    /// The minutes a channel change takes, from the seconds `otbr/set_channel` answers
    /// (`Math.floor(result.delay / 60)`).
    public static func channelChangeMinutes(from value: HADashboardValue) -> Int {
        Int(((value["delay"]?.doubleValue ?? 0) / 60).rounded(.down))
    }
}
