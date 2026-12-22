import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// The frontend's addresses of the slice are read, with what they carry, and written back.
struct RegistriesRouteTests {
    @Test(arguments: [
        ("/config/areas", RegistriesRoute.areas),
        ("/config/areas/dashboard", .areas),
        ("/config/areas/area/living_room", .area(areaId: "living_room")),
        ("/config/labels", .labels),
        ("/config/category/automation", .categories(scope: .automation)),
        ("/config/category/helpers", .categories(scope: .helpers)),
        ("/config/tags", .tags),
        ("/config/person", .people),
        ("/config/person/edit/anne", .person(personId: "anne")),
        ("/config/zone", .zones),
        ("/config/zone/new", .newZone),
        ("/config/zone/edit/zone.home", .zone(entityId: "zone.home")),
        ("/config/zone/edit/zone.office", .zone(entityId: "zone.office")),
        ("/config/users", .users),
        ("/config/devices/device/abc123", .device(deviceId: "abc123")),
        ("/config/integrations/integration/hue", .integration(domain: "hue")),
        ("/config/integrations/dashboard/add", .addIntegration(domain: nil, brand: nil)),
        ("/config/integrations/dashboard/add?domain=mqtt", .addIntegration(domain: "mqtt", brand: nil)),
        ("/config/integrations/dashboard/add?brand=google", .addIntegration(domain: nil, brand: "google")),
        ("/config/application_credentials", .applicationCredentials),
        ("/config/helpers/add", .addHelper(domain: nil)),
        ("/config/helpers/add?domain=input_boolean", .addHelper(domain: "input_boolean")),
        ("/config/entities/entity/light.ceiling", .entitySettings(entityId: "light.ceiling")),
    ])
    func readsAnAddress(address: String, route: RegistriesRoute) {
        #expect(RegistriesRoute(address: address) == route)
    }

    @Test(arguments: [
        "/config", "/config/devices", "/config/devices/dashboard", "/config/integrations",
        "/config/integrations/dashboard", "/config/helpers", "/config/entities", "/config/zone/edit",
        "/config/category/made_up", "/config/automation/edit/new", "/profile", "/config/areas/area",
        "/config/person/edit", "/lovelace/0", "",
    ])
    func leavesOtherAddressesAlone(address: String) {
        #expect(RegistriesRoute(address: address) == nil)
    }

    @Test(arguments: [
        RegistriesRoute.areas, .area(areaId: "living_room"), .labels, .categories(scope: .script), .tags, .people,
        .person(personId: "anne"), .zones, .newZone, .zone(entityId: "zone.home"), .users,
        .device(deviceId: "abc"), .integration(domain: "hue"), .addIntegration(domain: nil, brand: nil),
        .addIntegration(domain: "mqtt", brand: nil), .addIntegration(domain: nil, brand: "google"),
        .applicationCredentials, .addHelper(domain: nil), .addHelper(domain: "timer"),
        .entitySettings(entityId: "light.ceiling"),
    ])
    func writesItsAddressBack(route: RegistriesRoute) {
        #expect(RegistriesRoute(address: route.address) == route)
    }

    @Test func writesTheFrontendsAddresses() {
        #expect(RegistriesRoute.areas.address == "/config/areas/dashboard")
        #expect(RegistriesRoute.newZone.address == "/config/zone/new")
        #expect(RegistriesRoute.zone(entityId: "zone.home").address == "/config/zone/edit/zone.home")
        #expect(RegistriesRoute.addHelper(domain: "timer").address == "/config/helpers/add?domain=timer")
        #expect(RegistriesRoute.addIntegration(domain: "mqtt", brand: nil).address
            == "/config/integrations/dashboard/add?domain=mqtt")
    }
}
