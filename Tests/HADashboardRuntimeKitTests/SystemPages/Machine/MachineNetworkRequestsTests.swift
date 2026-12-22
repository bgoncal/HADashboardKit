import HADashboardRuntimeKit
import Testing

/// The network page's requests against the frontend's (`src/data/network.ts`, `src/data/http.ts`,
/// `src/data/core.ts`, `src/data/cloud.ts`, `src/data/hassio/network.ts`, `src/data/hassio/host.ts`).
@Suite
struct MachineNetworkRequestsTests {
    @Test
    func adapters() {
        let read = SystemPagesServerRequest.networkAdapters.call
        #expect(read == .read("network"))
        let write = SystemPagesServerRequest.configureNetworkAdapters(["end0", "wlan0"]).call
        #expect(write.transport == .webSocket(type: "network/configure"))
        #expect(write.fields == ["config": ["configured_adapters": ["end0", "wlan0"]]])
        #expect(write.changesServer)
        #expect(!write.isDestructive)
        #expect(SystemPagesServerRequest.configureNetworkAdapters([]).call.fields
            == ["config": ["configured_adapters": []]])
    }

    @Test
    func addresses() {
        #expect(SystemPagesServerRequest.networkURLs.call == .read("network/url"))
        #expect(SystemPagesServerRequest.networkCloudStatus.call == .read("cloud/status"))
        let save = SystemPagesServerRequest.saveNetworkURLs(external: "https://home.example.com", internal: nil).call
        #expect(save.transport == .webSocket(type: "config/core/update"))
        // Both are always sent: `null` hands an address back to Home Assistant.
        #expect(save.fields == .object(["external_url": "https://home.example.com", "internal_url": .null]))
        #expect(save.changesServer)
        #expect(!save.isDestructive)
    }

    @Test
    func httpServer() {
        #expect(SystemPagesServerRequest.httpConfig.call == .read("http/config"))
        let save = SystemPagesServerRequest.saveHTTPConfig(["server_port": 8443]).call
        #expect(save.transport == .webSocket(type: "http/config/configure"))
        #expect(save.fields == ["config": ["server_port": 8443]])
        #expect(save.changesServer)
        #expect(save.isDestructive)
        // Reverting a trial is the same command with no settings.
        let revert = SystemPagesServerRequest.saveHTTPConfig(nil).call
        #expect(revert.fields == .object(["config": .null]))
        #expect(revert.isDestructive)
        let promote = SystemPagesServerRequest.promoteHTTPConfig.call
        #expect(promote.transport == .webSocket(type: "http/config/promote"))
        #expect(promote.fields == [:])
        #expect(promote.changesServer)
        #expect(!promote.isDestructive)
    }

    @Test
    func supervisorInterfaces() {
        let info = SystemPagesServerRequest.supervisorNetworkInfo.call
        #expect(info.fields == ["endpoint": "/network/info", "method": "get"])
        #expect(!info.changesServer)
        let update = SystemPagesServerRequest.updateNetworkInterface("end0", options: ["enabled": true]).call
        #expect(update.transport == .webSocket(type: "supervisor/api"))
        #expect(update.fields == .object([
            "endpoint": "/network/interface/end0/update",
            "method": "post",
            "data": ["enabled": true],
            "timeout": .null,
        ]))
        #expect(update.changesServer)
        #expect(update.isDestructive)
        #expect(update.key == "supervisor/api POST /network/interface/end0/update")
        let scan = SystemPagesServerRequest.scanAccessPoints(interface: "wlan0").call
        #expect(scan.fields == .object([
            "endpoint": "/network/interface/wlan0/accesspoints",
            "method": "get",
            "timeout": .null,
        ]))
        #expect(!scan.changesServer)
    }

    @Test
    func hostname() {
        let call = SystemPagesServerRequest.setHostname("yellow").call
        #expect(call.fields == ["endpoint": "/host/options", "method": "post", "data": ["hostname": "yellow"]])
        #expect(call.changesServer)
        #expect(call.isDestructive)
    }

    @Test
    func addressesOfThePage() {
        #expect(SystemPagesRoute(address: "/config/network") == .network)
        #expect(SystemPagesRoute(address: "/config/network/") == .network)
        #expect(SystemPagesRoute.network.address == "/config/network")
    }
}
