import HADashboardRuntimeKit
import Testing

struct DashboardDragPayloadTests {
    private let path: DashboardConfigPath = ["views", 0, "sections", 1, "cards", 2]

    @Test func whatIsDraggedIsReadWhereItIsDropped() {
        let payload = DashboardDragPayload(path: path, token: "a-1")
        #expect(DashboardDragPayload(string: payload.string, token: "a-1") == payload)
    }

    @Test func otherTextAndDragsFromBeforeAnEditAreNot() {
        let text = DashboardDragPayload(path: path, token: "a-1").string
        #expect(DashboardDragPayload(string: text, token: "a-2") == nil)
        #expect(DashboardDragPayload(string: "views/0", token: "a-1") == nil)
        #expect(DashboardDragPayload(string: "", token: "") == nil)
    }
}
