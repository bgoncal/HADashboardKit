import HADashboardRuntimeKit
import Testing

@Suite
struct SystemPagesServerCallTests {
    @Test
    func restMethodsAreTheHTTPVerbs() {
        #expect(SystemPagesRESTMethod.allCases.map(\.rawValue) == ["GET", "POST", "DELETE"])
    }

    @Test
    func aReadChangesNothing() {
        let call = SystemPagesServerCall.read("backup/info")
        #expect(call.transport == .webSocket(type: "backup/info"))
        #expect(call.fields == [:])
        #expect(!call.changesServer)
        #expect(!call.isDestructive)
        #expect(call.key == "backup/info")
    }

    @Test
    func aWriteChangesTheServer() {
        let call = SystemPagesServerCall.write("backup/delete", ["backup_id": "a"], isDestructive: true)
        #expect(call.changesServer)
        #expect(call.isDestructive)
        #expect(call.fields == ["backup_id": "a"])
    }

    @Test
    func anActionIsCallService() {
        let call = SystemPagesServerCall.service("homeassistant", "restart", isDestructive: true)
        #expect(call.transport == .webSocket(type: "call_service"))
        #expect(call.fields == ["domain": "homeassistant", "service": "restart"])
        #expect(call.changesServer)
        #expect(call.key == "call_service homeassistant.restart")
        let withData = SystemPagesServerCall.service("recorder", "purge", data: ["keep_days": 3])
        #expect(withData.fields == ["domain": "recorder", "service": "purge", "service_data": ["keep_days": 3]])
    }

    @Test
    func aSupervisorCallNamesItsEndpoint() {
        let read = SystemPagesServerCall.supervisor("/host/info")
        #expect(read.transport == .webSocket(type: "supervisor/api"))
        #expect(read.fields == ["endpoint": "/host/info", "method": "get"])
        #expect(!read.changesServer)
        #expect(read.key == "supervisor/api GET /host/info")
        let write = SystemPagesServerCall.supervisor(
            "/host/reboot",
            method: "post",
            timeout: 60,
            isDestructive: true
        )
        #expect(write.fields == ["endpoint": "/host/reboot", "method": "post", "timeout": 60])
        #expect(write.changesServer)
        #expect(write.isDestructive)
        #expect(write.key == "supervisor/api POST /host/reboot")
    }

    @Test
    func aRESTCallIsKeyedWithoutItsQuery() {
        let get = SystemPagesServerCall.get("/api/error_log", answersText: true)
        #expect(get.transport == .rest(method: .get, path: "/api/error_log"))
        #expect(get.answersText)
        #expect(!get.changesServer)
        #expect(SystemPagesServerCall.get("/api/hassio/host/logs?lines=100").key == "GET /api/hassio/host/logs")
        let post = SystemPagesServerCall.post("/api/states/sensor.a", ["state": "1"])
        #expect(post.changesServer)
        #expect(post.fields == ["state": "1"])
        #expect(post.key == "POST /api/states/sensor.a")
        #expect(!SystemPagesServerCall.post("/api/config/core/check_config", changesServer: false).changesServer)
    }
}
