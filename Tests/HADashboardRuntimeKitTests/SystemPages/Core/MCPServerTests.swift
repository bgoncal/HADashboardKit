import HADashboardRuntimeKit
import Testing

/// What the Model Context Protocol server's card asks (`data/llm.ts`, `data/config_entries.ts`) and
/// how it reads the language model APIs.
struct MCPServerTests {
    @Test func theAPIsAreReadByName() {
        let apis = MCPServerAPI.list(from: [
            "apis": [["id": "stateless_assist", "name": "Stateless Assist"], ["name": "No id"], ["id": "assist"]],
        ])
        #expect(apis == [
            MCPServerAPI(id: "assist", name: "assist"),
            MCPServerAPI(id: "stateless_assist", name: "Stateless Assist"),
        ])
        #expect(apis.map(\.path) == ["/api/mcp/assist", "/api/mcp/stateless_assist"])
        #expect(MCPServerAPI.list(from: .null).isEmpty)
    }

    @Test func readingChangesNothing() {
        #expect(SystemPagesServerRequest.languageModelAPIs.call == .read("llm/api/list"))
        #expect(
            SystemPagesServerRequest.configEntries(domain: "mcp_server").call
                == .read("config_entries/get", ["domain": "mcp_server"])
        )
    }

    @Test func enablingAnEntrySaysNobodyDisablesIt() {
        let request = SystemPagesServerRequest.enableConfigEntry(entryId: "abc")
        #expect(request.call.transport == .webSocket(type: "config_entries/disable"))
        #expect(request.call.fields == .object(["entry_id": "abc", "disabled_by": .null]))
        #expect(request.changesServer)
        #expect(!request.isDestructive)
    }

    @Test func deletingAnEntryCannotBeTakenBack() {
        let request = SystemPagesServerRequest.deleteConfigEntry(entryId: "abc")
        #expect(request.call.transport == .rest(method: .delete, path: "/api/config/config_entries/entry/abc"))
        #expect(request.changesServer)
        #expect(request.isDestructive)
    }
}
