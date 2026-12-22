import Foundation

/// What the Thread panel reads from the server or asks it to do, one case per call, with the
/// fields the frontend sends (`src/data/thread.ts`), the OpenThread border router's among them
/// (`src/data/otbr.ts`).
public enum ThreadServerRequest: IntegrationPanelRequest {
    /// `thread/list_datasets`: the Thread networks the server keeps the credentials of.
    case listDatasets
    /// `thread/get_dataset_tlv`: a network's credentials, as TLV.
    case datasetTLV(datasetId: String)
    /// `thread/add_dataset_tlv`: keeps a network's credentials. The panel's source is `manual`.
    case addDatasetTLV(source: String, tlv: String)
    /// `thread/delete_dataset`: forgets a network's credentials.
    case deleteDataset(datasetId: String)
    /// `thread/set_preferred_dataset`: makes a network the one new devices are put on.
    case setPreferredDataset(datasetId: String)
    /// `thread/set_preferred_border_agent`: the border router whose credentials the phones are
    /// given for a network. A router without a border agent id is sent as `null`.
    case setPreferredBorderAgent(datasetId: String, borderAgentId: String?, extendedAddress: String)
    /// `otbr/info`: the OpenThread border routers Home Assistant manages, by extended address.
    case otbrInfo
    /// `otbr/create_network`: resets a border router and has it form a new network.
    case otbrCreateNetwork(extendedAddress: String)
    /// `otbr/set_network`: has a border router leave its network and join the one of a dataset.
    case otbrSetNetwork(extendedAddress: String, datasetId: String)
    /// `otbr/set_channel`: moves a border router's network to another channel. Answers the delay,
    /// in seconds, after which the move happens.
    case otbrSetChannel(extendedAddress: String, channel: Int)

    public var message: IntegrationServerMessage {
        switch self {
        case .listDatasets:
            .command(type: "thread/list_datasets", data: [:])
        case let .datasetTLV(datasetId):
            .command(type: "thread/get_dataset_tlv", data: ["dataset_id": .string(datasetId)])
        case let .addDatasetTLV(source, tlv):
            .command(type: "thread/add_dataset_tlv", data: ["source": .string(source), "tlv": .string(tlv)])
        case let .deleteDataset(datasetId):
            .command(type: "thread/delete_dataset", data: ["dataset_id": .string(datasetId)])
        case let .setPreferredDataset(datasetId):
            .command(type: "thread/set_preferred_dataset", data: ["dataset_id": .string(datasetId)])
        case let .setPreferredBorderAgent(datasetId, borderAgentId, extendedAddress):
            // Built as a dictionary: a literal of the value's own would leave the null out.
            .command(type: "thread/set_preferred_border_agent", data: .object([
                "dataset_id": .string(datasetId),
                "border_agent_id": borderAgentId.map(HADashboardValue.string) ?? .null,
                "extended_address": .string(extendedAddress),
            ]))
        case .otbrInfo:
            .command(type: "otbr/info", data: [:])
        case let .otbrCreateNetwork(extendedAddress):
            .command(type: "otbr/create_network", data: ["extended_address": .string(extendedAddress)])
        case let .otbrSetNetwork(extendedAddress, datasetId):
            .command(
                type: "otbr/set_network",
                data: ["extended_address": .string(extendedAddress), "dataset_id": .string(datasetId)]
            )
        case let .otbrSetChannel(extendedAddress, channel):
            .command(
                type: "otbr/set_channel",
                data: ["extended_address": .string(extendedAddress), "channel": .number(Double(channel))]
            )
        }
    }

    public var changesServer: Bool {
        switch self {
        case .listDatasets, .datasetTLV, .otbrInfo:
            false
        case .addDatasetTLV, .deleteDataset, .setPreferredDataset, .setPreferredBorderAgent, .otbrCreateNetwork,
             .otbrSetNetwork, .otbrSetChannel:
            true
        }
    }

    /// Forgetting a network's credentials, resetting a border router, moving it to another network
    /// and changing its channel cut devices off or cannot be taken back. Choosing the preferred
    /// network or router can be chosen back, and the frontend asks nothing before it.
    public var isDestructive: Bool {
        switch self {
        case .deleteDataset, .otbrCreateNetwork, .otbrSetNetwork, .otbrSetChannel:
            true
        case .listDatasets, .datasetTLV, .addDatasetTLV, .setPreferredDataset, .setPreferredBorderAgent, .otbrInfo:
            false
        }
    }
}
