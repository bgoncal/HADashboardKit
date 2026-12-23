import HADashboardRuntimeKit
import Testing

/// `test/panels/lovelace/editor/lovelace-path.test.ts`, the part about addresses. Its test of
/// `normalizeCardPath` is left out: only the frontend's custom layouts use the old form it reads.
@Suite("Dashboard editor: addresses")
struct DashboardConfigPathTests {
    @Test(arguments: [
        ("views/0/sections/1/cards/2", ["views", 0, "sections", 1, "cards", 2]),
        ("views/0/header/card", ["views", 0, "header", "card"]),
        ("views/12", ["views", 12]),
        ("", []),
    ] as [(String, DashboardConfigPath)])
    func roundTrips(text: String, path: DashboardConfigPath) {
        #expect(path.description == text)
        #expect(DashboardConfigPath(string: text) == path)
    }

    @Test func resolvesTheKindFromTheLastKey() {
        #expect((["views", 0, "header", "card"] as DashboardConfigPath).itemKind == .card)
        #expect((["views", 0, "cards", 1] as DashboardConfigPath).itemKind == .card)
        #expect((["views", 0, "badges", 1] as DashboardConfigPath).itemKind == .badge)
        #expect((["views", 0] as DashboardConfigPath).itemKind == .view)
        #expect((["views", 0, "sidebar", "sections", 0] as DashboardConfigPath).itemKind == .section)
        #expect((["views", 0, "header"] as DashboardConfigPath).itemKind == nil)
        #expect(DashboardConfigPath.root.itemKind == nil)
    }

    @Test func detectsSlots() {
        #expect((["views", 0, "header", "card"] as DashboardConfigPath).target == .slot)
        #expect((["views", 0, "cards"] as DashboardConfigPath).target == .list)
        #expect((["views", 0, "cards", 1] as DashboardConfigPath).target == .item)
        #expect((["views", 0, "header"] as DashboardConfigPath).target == .node)
        #expect((["views", 0] as DashboardConfigPath).target == .item)
    }

    @Test func parentAndView() {
        #expect((["views", 0, "cards", 1] as DashboardConfigPath).parent == ["views", 0, "cards"])
        #expect(DashboardConfigPath.root.parent == .root)
        #expect((["views", 1, "sections", 0, "cards", 2] as DashboardConfigPath).view == ["views", 1])
        #expect((["views", 1] as DashboardConfigPath).view == ["views", 1])
        #expect((["views", 1, "cards", 3] as DashboardConfigPath).viewIndex == 1)
        #expect((["title"] as DashboardConfigPath).viewIndex == nil)
    }

    @Test func aPathIsNotItsOwnAncestor() {
        #expect((["views", 0] as DashboardConfigPath).isAncestor(of: ["views", 0, "cards", 1]))
        #expect(!(["views", 0] as DashboardConfigPath).isAncestor(of: ["views", 0]))
        #expect(!(["views", 0, "cards", 1] as DashboardConfigPath).isAncestor(of: ["views", 0]))
        #expect(!(["views", 1] as DashboardConfigPath).isAncestor(of: ["views", 0, "cards", 1]))
    }

    @Test func kindsKnowTheirLists() {
        #expect(DashboardItemKind.allCases.map(\.listKey) == ["views", "sections", "cards", "badges"])
    }
}
