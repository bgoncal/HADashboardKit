import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// The addresses the frontend redirects by itself, and where it ends on for each.
struct FrontendAddressResolverTests {
    @Test func aRoutersAddressIsItsDefaultPage() {
        let expected = [
            "/config": "/config/dashboard",
            "/config/apps": "/config/apps/installed",
            "/config/areas": "/config/areas/dashboard",
            "/config/automation": "/config/automation/dashboard",
            "/config/backup": "/config/backup/overview",
            "/config/blueprint": "/config/blueprint/dashboard",
            "/config/bluetooth": "/config/bluetooth/dashboard",
            "/config/cloud": "/config/cloud/start",
            "/config/devices": "/config/devices/dashboard",
            "/config/hardware": "/config/hardware/overview",
            "/config/infrared": "/config/infrared/dashboard",
            "/config/integrations": "/config/integrations/dashboard",
            "/config/lorawan": "/config/lorawan/overview",
            "/config/lovelace": "/config/lovelace/dashboards",
            "/config/matter": "/config/matter/dashboard",
            "/config/mqtt": "/config/mqtt/dashboard",
            "/config/radio-frequency": "/config/radio-frequency/dashboard",
            "/config/scene": "/config/scene/dashboard",
            "/config/script": "/config/script/dashboard",
            "/config/thread": "/config/thread/dashboard",
            "/config/voice-assistants": "/config/voice-assistants/assistants",
            "/config/zha": "/config/zha/dashboard",
            "/config/zwave_js": "/config/zwave_js/picker",
            "/marketplace": "/marketplace/browse",
            "/profile": "/profile/dashboard",
        ]
        #expect(Set(FrontendAddressResolver.defaultPages.keys) == Set(expected.keys))
        for (address, canonical) in expected {
            #expect(FrontendAddressResolver.resolve(address) == canonical)
            // A page that is named is left alone.
            #expect(FrontendAddressResolver.resolve(canonical) == canonical)
        }
    }

    @Test func theQueryAndTheFragmentAreKept() {
        #expect(
            FrontendAddressResolver.resolve("/config/lovelace?search=energy")
                == "/config/lovelace/dashboards?search=energy"
        )
        #expect(FrontendAddressResolver.resolve("/config/integrations?status=x#top")
            == "/config/integrations/dashboard?status=x#top")
        #expect(
            FrontendAddressResolver.resolve("/config/logs?provider=supervisor")
                == "/config/logs?provider=supervisor"
        )
    }

    @Test func pagesThatAreNamedAreLeftAlone() {
        for address in [
            "/config/lovelace/dashboards",
            "/config/lovelace/resources",
            "/config/hardware/overview",
            "/config/devices/device/abc",
            "/config/integrations/integration/hue",
            "/config/backup/details/123",
            "/lovelace/0",
            "/energy",
            "/",
            "",
            "/config/",
            "/profile/security",
        ] {
            #expect(FrontendAddressResolver.resolve(address) == address)
        }
    }

    @Test func theDeveloperToolsAreTheToolsOfTheSettings() {
        #expect(FrontendAddressResolver.resolve("/developer-tools") == "/config/tools/yaml")
        #expect(FrontendAddressResolver.resolve("/developer-tools/state") == "/config/tools/state")
        #expect(FrontendAddressResolver.resolve("/config/developer-tools/template") == "/config/tools/template")
        #expect(FrontendAddressResolver.resolve("/developer-tools/service?service=light.turn_on")
            == "/config/tools/action?service=light.turn_on")
        #expect(FrontendAddressResolver.resolve("/config/tools") == "/config/tools/yaml")
        #expect(FrontendAddressResolver.resolve("/config/tools/service") == "/config/tools/action")
        #expect(FrontendAddressResolver.resolve("/config/tools/statistics") == "/config/tools/statistics")
    }

    @Test func customizeIsTheSettingsFirstPage() {
        #expect(FrontendAddressResolver.resolve("/config/customize") == "/config/dashboard")
    }

    @Test func anAppOpensOnItsInformation() {
        #expect(FrontendAddressResolver.resolve("/config/app/core_ssh") == "/config/app/core_ssh/info")
        #expect(FrontendAddressResolver.resolve("/config/app/core_ssh/logs") == "/config/app/core_ssh/logs")
    }

    @Test func allHardwareNeedsASupervisor() {
        #expect(FrontendAddressResolver.resolve("/config/hardware/all") == "/config/hardware/all")
        #expect(FrontendAddressResolver.resolve("/config/hardware/all", loadedComponents: ["hassio"])
            == "/config/hardware/all")
        #expect(FrontendAddressResolver.resolve("/config/hardware/all", loadedComponents: ["energy"])
            == "/config/hardware/overview")
    }

    @Test func theEnergyConfigurationOpensOnATab() {
        #expect(FrontendAddressResolver.resolve("/config/energy") == "/config/energy/electricity")
        #expect(
            FrontendAddressResolver.resolve("/config/energy?historyBack=1")
                == "/config/energy/electricity?historyBack=1"
        )
        #expect(FrontendAddressResolver.resolve("/config/energy/nope") == "/config/energy/electricity")
        #expect(FrontendAddressResolver.resolve("/config/energy/gas") == "/config/energy/gas")
        #expect(FrontendAddressResolver.resolve("/config/energy/gas/solar/new") == "/config/energy/gas")
        #expect(FrontendAddressResolver.resolve("/config/energy/electricity/grid") == "/config/energy/electricity")
        #expect(FrontendAddressResolver.resolve("/config/energy/electricity/grid/") == "/config/energy/electricity")
        #expect(FrontendAddressResolver.resolve("/config/energy/electricity/grid/sensor.energy%20total")
            == "/config/energy/electricity/grid/sensor.energy%20total")
    }

    // MARK: - The energy configuration's own addresses

    @Test func theEnergyVocabulariesAreNamedAsTheFrontendNamesThem() {
        #expect(EnergyConfigTab.allCases.map(\.rawValue) == ["electricity", "gas", "water", "heat", "unknown"])
        #expect(EnergyConfigFeatures(heatAndFixedCosts: true).tabs.map(\.rawValue) == ["electricity", "gas", "water", "heat"])
        #expect(EnergyConfigEditorKind.allCases.map(\.rawValue) == [
            "grid", "solar", "home", "battery", "device", "fixed_cost", "gas", "heat", "water", "unknown",
        ])
        #expect(EnergyConfigTab.electricity.editorKinds.map(\.rawValue) == [
            "grid", "solar", "home", "battery", "device", "fixed_cost",
        ])
        #expect(EnergyConfigTab.gas.editorKinds.map(\.rawValue) == ["gas", "device", "fixed_cost"])
        #expect(EnergyConfigTab.heat.editorKinds.map(\.rawValue) == ["heat", "device", "fixed_cost"])
        #expect(EnergyConfigTab.water.editorKinds.map(\.rawValue) == ["water", "device", "fixed_cost"])
        #expect(EnergyConfigTab.unknown.editorKinds.isEmpty)
        #expect(EnergyConfigFeatures(heatAndFixedCosts: true).tabs.map(\.fixedCostType) == ["grid", "gas", "water", "heat"])
        #expect(EnergyConfigTab.unknown.fixedCostType == nil)
    }

    @Test func anEnergyAddressIsItsTabAndItsEditor() {
        #expect(EnergyConfigRoute(address: "/config/energy") == EnergyConfigRoute(tab: .electricity))
        #expect(EnergyConfigRoute(address: "/config/energy/water?x=1") == EnergyConfigRoute(tab: .water))
        #expect(EnergyConfigRoute(address: "/config/energy/unknown") == EnergyConfigRoute(tab: .electricity))
        #expect(EnergyConfigRoute(address: "/config/energy/electricity/solar/new") == EnergyConfigRoute(
            tab: .electricity,
            editor: .init(kind: .solar, key: "new")
        ))
        #expect(EnergyConfigRoute(address: "/config/energy/electricity/solar/new")?.editor?.isNew == true)
        #expect(
            EnergyConfigRoute(address: "/config/energy/electricity/grid/sensor.grid%3Atotal%2Fa/b")
                == EnergyConfigRoute(tab: .electricity, editor: .init(kind: .grid, key: "sensor.grid:total/a/b"))
        )
        #expect(EnergyConfigRoute(address: "/config/energy/heat/device/sensor.radiator") == EnergyConfigRoute(
            tab: .heat,
            editor: .init(kind: .device, key: "sensor.radiator")
        ))
        #expect(EnergyConfigRoute(address: "/config/energy/water/unknown/x") == EnergyConfigRoute(tab: .water))
        #expect(EnergyConfigRoute(address: "/config/energetic") == nil)
        #expect(EnergyConfigRoute(address: "/energy") == nil)
    }

    @Test func anEnergyRouteWritesItsAddressBack() {
        #expect(EnergyConfigRoute(tab: .gas).address == "/config/energy/gas")
        #expect(EnergyConfigRoute(tab: .unknown).address == "/config/energy/electricity")
        #expect(
            EnergyConfigRoute(tab: .electricity, editor: .init(kind: .fixedCost, key: "Standing charge é/1")).address
                == "/config/energy/electricity/fixed_cost/Standing%20charge%20%C3%A9%2F1"
        )
        let route = EnergyConfigRoute(tab: .electricity, editor: .init(kind: .grid, key: "sensor.a:b c"))
        #expect(EnergyConfigRoute(address: route.address) == route)
    }
}
