#if os(tvOS)
@testable import HADashboardTVKit
import Testing

struct TVEntityTileTests {
    private func tile(_ options: [String: HADashboardValue] = [:], entity: String = "light.a") throws -> TVEntityTile {
        var value = options
        value["entity"] = .string(entity)
        return try TVEntityTile(#require(HADashboardTileCard(value: .object(value))))
    }

    @Test(arguments: [Domain.light, .switch, .fan, .scene, .button, .inputBoolean])
    func actsOnWhatIsSafeToActOn(domain: Domain) throws {
        let tile = try tile()
        #expect(tile.selectAction(domain: domain) == .toggle)
    }

    @Test(arguments: [Domain.lock, .cover, .alarmControlPanel, .valve, .sensor, .climate, .automation])
    func opensTheDetailsOfTheRest(domain: Domain) throws {
        let tile = try tile()
        #expect(tile.selectAction(domain: domain) == .moreInfo(entityId: nil))
    }

    @Test func doesWhatItsConfigurationSays() throws {
        let configured = try tile(["tap_action": ["action": "navigate", "navigation_path": "/lovelace/1"]])
        #expect(configured.selectAction(domain: .light) == .navigate(path: "/lovelace/1", replace: false))
    }

    @Test func aTileThatOnlyOpensDetailsStillActsFromItsIcon() throws {
        let configured = try tile(["tap_action": ["action": "more-info"]])
        #expect(configured.selectAction(domain: .light) == .toggle)
    }

    @Test func anIconThatDoesNothingLeavesTheDetails() throws {
        let configured = try tile(["icon_tap_action": ["action": "none"]])
        #expect(configured.selectAction(domain: .light) == .moreInfo(entityId: nil))
    }

    /// The menu always has the details; an action the configuration gives to holding is beside them.
    @Test func holdingOffersWhatTheConfigurationSays() throws {
        let plain = try tile()
        #expect(plain.menuAction == nil)
        let details = try tile(["hold_action": ["action": "more-info"]])
        #expect(details.menuAction == nil)
        let configured = try tile(["hold_action": ["action": "toggle"]])
        #expect(configured.menuAction == .toggle)
    }

    @Test func aRowWithNoSwitchOnlyOpensDetails() throws {
        let rows = HADashboardEntitiesCard(value: [
            "entities": ["light.a", ["type": "simple-entity", "entity": "light.a"]],
        ]).entityRows
        #expect(rows.map { TVEntityTile($0).selectAction(domain: .light) } == [.toggle, .moreInfo(entityId: nil)])
    }
}
#endif
