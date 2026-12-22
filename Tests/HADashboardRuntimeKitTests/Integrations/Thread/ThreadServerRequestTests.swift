import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// What the Thread panel sends the server, field by field, as `src/data/thread.ts` and
/// `src/data/otbr.ts` send it.
struct ThreadServerRequestTests {
    @Test func theDatasetsCommands() {
        #expect(ThreadServerRequest.listDatasets.message == .command(type: "thread/list_datasets", data: [:]))
        #expect(ThreadServerRequest.datasetTLV(datasetId: "01D").message
            == .command(type: "thread/get_dataset_tlv", data: ["dataset_id": "01D"]))
        #expect(ThreadServerRequest.addDatasetTLV(source: "manual", tlv: "0e08").message
            == .command(type: "thread/add_dataset_tlv", data: ["source": "manual", "tlv": "0e08"]))
        #expect(ThreadServerRequest.deleteDataset(datasetId: "01D").message
            == .command(type: "thread/delete_dataset", data: ["dataset_id": "01D"]))
        #expect(ThreadServerRequest.setPreferredDataset(datasetId: "01D").message
            == .command(type: "thread/set_preferred_dataset", data: ["dataset_id": "01D"]))
    }

    @Test func thePreferredBorderAgentIsSentEvenWithoutAnId() {
        #expect(ThreadServerRequest.setPreferredBorderAgent(
            datasetId: "01D",
            borderAgentId: "agent",
            extendedAddress: "aabb"
        ).message == .command(
            type: "thread/set_preferred_border_agent",
            data: ["dataset_id": "01D", "border_agent_id": "agent", "extended_address": "aabb"]
        ))
        let withoutId = ThreadServerRequest.setPreferredBorderAgent(
            datasetId: "01D",
            borderAgentId: nil,
            extendedAddress: "aabb"
        )
        // `null`, not left out: the frontend sends the field either way.
        #expect(withoutId.message.data.objectValue?["border_agent_id"] == .null)
        #expect(withoutId.message.data.objectValue?.count == 3)
    }

    @Test func theBorderRoutersCommands() {
        #expect(ThreadServerRequest.otbrInfo.message == .command(type: "otbr/info", data: [:]))
        #expect(ThreadServerRequest.otbrCreateNetwork(extendedAddress: "aabb").message
            == .command(type: "otbr/create_network", data: ["extended_address": "aabb"]))
        #expect(ThreadServerRequest.otbrSetNetwork(extendedAddress: "aabb", datasetId: "01D").message
            == .command(type: "otbr/set_network", data: ["extended_address": "aabb", "dataset_id": "01D"]))
        #expect(ThreadServerRequest.otbrSetChannel(extendedAddress: "aabb", channel: 25).message
            == .command(type: "otbr/set_channel", data: ["extended_address": "aabb", "channel": 25]))
    }

    @Test func theRoutersAreFollowed() {
        #expect(ThreadServerSubscription.discoverRouters.message
            == .command(type: "thread/discover_routers", data: [:]))
        #expect(!ThreadServerSubscription.discoverRouters.changesServer)
        #expect(!ThreadServerSubscription.discoverRouters.isDestructive)
    }

    private static let all: [ThreadServerRequest] = [
        .listDatasets, .datasetTLV(datasetId: "a"), .addDatasetTLV(source: "manual", tlv: "0e"),
        .deleteDataset(datasetId: "a"), .setPreferredDataset(datasetId: "a"),
        .setPreferredBorderAgent(datasetId: "a", borderAgentId: nil, extendedAddress: "b"), .otbrInfo,
        .otbrCreateNetwork(extendedAddress: "b"), .otbrSetNetwork(extendedAddress: "b", datasetId: "a"),
        .otbrSetChannel(extendedAddress: "b", channel: 15),
    ]

    @Test func onlyReadingChangesNothing() {
        #expect(Self.all.filter { !$0.changesServer } == [.listDatasets, .datasetTLV(datasetId: "a"), .otbrInfo])
    }

    @Test func whatCutsDevicesOffIsFlagged() {
        #expect(Self.all.filter(\.isDestructive) == [
            .deleteDataset(datasetId: "a"), .otbrCreateNetwork(extendedAddress: "b"),
            .otbrSetNetwork(extendedAddress: "b", datasetId: "a"), .otbrSetChannel(extendedAddress: "b", channel: 15),
        ])
        let destructiveChange = Self.all.filter(\.isDestructive).allSatisfy { $0.changesServer }
        #expect(destructiveChange)
        #expect(IntegrationsServerRequest.thread(.deleteDataset(datasetId: "a")).isDestructive)
    }
}
