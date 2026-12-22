import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// The addresses the dashboards slice has a page for, read from the frontend's real addresses and
/// written back.
struct DashboardsRouteTests {
    @Test func theDashboardsSettingsAreFoundUnderEverySpelling() {
        #expect(DashboardsRoute(address: "/config/lovelace/dashboards") == .dashboards)
        #expect(DashboardsRoute(address: "/config/lovelace") == .dashboards)
        #expect(DashboardsRoute(address: "/config/lovelace/dashboards?search=energy&sort=title") == .dashboards)
        #expect(DashboardsRoute(address: "/config/lovelace/resources") == .resources)
        #expect(DashboardsRoute(address: "/config/lovelace/resources#x") == .resources)
        #expect(DashboardsRoute(address: "/config/lovelace/nope") == nil)
    }

    @Test func theEnergyConfigurationIsFoundWithItsTabAndEditor() {
        #expect(DashboardsRoute(address: "/config/energy") == .energy(EnergyConfigRoute(tab: .electricity)))
        #expect(DashboardsRoute(address: "/config/energy/water") == .energy(EnergyConfigRoute(tab: .water)))
        #expect(DashboardsRoute(address: "/config/energy/electricity/battery/new") == .energy(EnergyConfigRoute(
            tab: .electricity,
            editor: .init(kind: .battery, key: "new")
        )))
        #expect(DashboardsRoute(address: "/config/energy/gas/gas/sensor.gas%20meter?historyBack=1") == .energy(
            EnergyConfigRoute(tab: .gas, editor: .init(kind: .gas, key: "sensor.gas meter"))
        ))
    }

    @Test func theProfilesPagesAreFoundByTheirSection() {
        #expect(ProfileSection.allCases.map(\.rawValue) == [
            "dashboard", "preferences", "localization", "browser", "security", "unknown",
        ])
        #expect(DashboardsRoute(address: "/profile") == .profile(.dashboard))
        #expect(DashboardsRoute(address: "/profile/dashboard") == .profile(.dashboard))
        #expect(DashboardsRoute(address: "/profile/general") == .profile(.dashboard))
        #expect(DashboardsRoute(address: "/profile/preferences") == .profile(.preferences))
        #expect(DashboardsRoute(address: "/profile/localization") == .profile(.localization))
        #expect(DashboardsRoute(address: "/profile/browser") == .profile(.browser))
        #expect(DashboardsRoute(address: "/profile/security?x=1") == .profile(.security))
        #expect(DashboardsRoute(address: "/profile/nope") == .profile(.unknown))
        #expect(ProfileSection(address: "/profiles") == nil)
        #expect(ProfileSection(address: "/config/profile") == nil)
    }

    @Test func aProfileSectionIsShownOnOneOfThePagesTabs() {
        #expect(ProfileSection.allCases.map(\.tab) == [.general, .general, .general, .general, .security, .general])
        #expect(ProfileSection.allCases.filter(\.isBrowserOnly) == [.browser])
        #expect(ProfileSection.security.address == "/profile/security")
        #expect(ProfileSection.unknown.address == "/profile/dashboard")
    }

    @Test func aMyLinkIsARouteOfItsOwn() {
        #expect(DashboardsRoute(address: "/_my_redirect/lovelace_dashboards") == .myLink(
            MyLink(key: "lovelace_dashboards")
        ))
        #expect(DashboardsRoute(address: "/_my_redirect/logs?provider=core") == .myLink(
            MyLink(key: "logs", query: ["provider": "core"])
        ))
    }

    @Test func otherSlicesAddressesAreNotRead() {
        for address in ["/config/logs", "/config/dashboard", "/config", "/energy", "/lovelace/0", "/", ""] {
            #expect(DashboardsRoute(address: address) == nil, "\(address)")
        }
    }

    @Test func aRouteWritesItsAddressBack() {
        let routes: [DashboardsRoute] = [
            .dashboards, .resources, .energy(EnergyConfigRoute(tab: .heat)),
            .energy(EnergyConfigRoute(tab: .electricity, editor: .init(kind: .grid, key: "sensor.a b"))),
            .profile(.security), .profile(.dashboard),
            .myLink(MyLink(key: "logs", query: ["raw": "1", "level": "a b"])),
        ]
        #expect(routes.map(\.address) == [
            "/config/lovelace/dashboards", "/config/lovelace/resources", "/config/energy/heat",
            "/config/energy/electricity/grid/sensor.a%20b", "/profile/security", "/profile/dashboard",
            "/_my_redirect/logs?level=a+b&raw=1",
        ])
        for route in routes {
            #expect(DashboardsRoute(address: route.address) == route)
        }
    }

    @Test func theSettingsPagesAreForAdministrators() {
        #expect(DashboardsRoute.dashboards.requiresAdmin)
        #expect(DashboardsRoute.resources.requiresAdmin)
        #expect(DashboardsRoute.energy(EnergyConfigRoute(tab: .gas)).requiresAdmin)
        #expect(!DashboardsRoute.profile(.security).requiresAdmin)
        #expect(!DashboardsRoute.myLink(MyLink(key: "info")).requiresAdmin)
    }
}
