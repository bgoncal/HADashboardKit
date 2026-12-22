import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// My links: the frontend's map of them, and where each leads on a server, as `ha-panel-my` works
/// it out.
struct MyLinkTests {
    private let everything: Set<String> = Set(MyLinkRedirect.all.compactMap(\.component))

    private func resolve(_ link: String, loaded: Set<String>? = nil) -> MyLinkResolution? {
        URL(string: link).flatMap { MyLinkResolver.resolve(url: $0, loadedComponents: loaded ?? everything) }
    }

    // MARK: - Vocabularies

    @Test func vocabulariesAreNamedAsTheFrontendNamesThem() {
        #expect(MyLinkParameterType.allCases.map(\.rawValue) == ["string", "string?", "url", "unknown"])
        #expect(MyLinkErrorKind.allCases.map(\.rawValue) == [
            "not_supported", "no_component", "no_supervisor", "not_app", "url_error", "unknown",
        ])
        #expect(MyLinkParameterType(frontendValue: "number") == .unknown)
        #expect(MyLinkParameterType.unknown.accepts("anything") == false)
        #expect(MyLinkRedirect.protocolIntegrations == ["zha", "zwave_js", "matter"])
        #expect(MyLink.host == "my.home-assistant.io")
        #expect(MyLink.panel == "_my_redirect")
    }

    // MARK: - The map

    @Test func theMapIsTheFrontendsRedirectForRedirect() {
        #expect(MyLinkRedirect.all.map(MyLinkFrontendMap.line) == MyLinkFrontendMap.lines)
        #expect(MyLinkRedirect.all.count == 121)
        #expect(Set(MyLinkRedirect.all.map(\.key)).count == MyLinkRedirect.all.count)
    }

    @Test func everyRedirectIsFoundByItsKey() {
        for redirect in MyLinkRedirect.all {
            #expect(MyLinkRedirect.redirect(forKey: redirect.key) == redirect)
        }
        #expect(MyLinkRedirect.redirect(forKey: "nope") == nil)
    }

    @Test func everyRedirectWithoutRequiredParametersLeadsToItsAddress() {
        for redirect in MyLinkRedirect.all where redirect.params.allSatisfy(\.type.isOptional) {
            let resolution = MyLinkResolver.resolve(MyLink(key: redirect.key), loadedComponents: everything)
            if redirect.redirect == MyLinkRedirect.appConfiguration {
                #expect(resolution == .appConfiguration)
            } else {
                #expect(resolution.address == redirect.redirect, "\(redirect.key)")
            }
        }
    }

    @Test func everyRedirectWithRequiredParametersIsRefusedWithoutThem() {
        for redirect in MyLinkRedirect.all where !redirect.params.allSatisfy(\.type.isOptional) {
            let resolution = MyLinkResolver.resolve(MyLink(key: redirect.key), loadedComponents: everything)
            #expect(resolution == .failure(MyLinkFailure(kind: .urlError)), "\(redirect.key)")
        }
    }

    // MARK: - Reading a link

    @Test func aPublicLinkIsItsKeyAndItsParameters() throws {
        let link = try #require(URL(string: "https://my.home-assistant.io/redirect/config_flow_start/?domain=hue"))
        #expect(MyLink(url: link) == MyLink(key: "config_flow_start", query: ["domain": "hue"]))
        let bare = try #require(URL(string: "https://my.home-assistant.io/redirect/integrations"))
        #expect(MyLink(url: bare) == MyLink(key: "integrations"))
        let upper = try #require(URL(string: "HTTPS://MY.HOME-ASSISTANT.IO/redirect/info/"))
        #expect(MyLink(url: upper) == MyLink(key: "info"))
    }

    @Test func otherAddressesAreNoMyLinks() throws {
        for address in [
            "https://my.home-assistant.io/",
            "https://my.home-assistant.io/create-link/",
            "https://my.home-assistant.io/redirected/info",
            "https://www.home-assistant.io/redirect/info/",
            "homeassistant://my.home-assistant.io/redirect/info/",
        ] {
            let url = try #require(URL(string: address))
            #expect(MyLink(url: url) == nil, "\(address)")
            #expect(MyLinkResolver.resolve(url: url, loadedComponents: []) == nil)
        }
        #expect(MyLink(address: "/config/info") == nil)
        #expect(MyLink(address: "/_my_redirected/info") == nil)
        #expect(MyLinkResolver.resolve(address: "/lovelace/0", loadedComponents: []) == nil)
    }

    @Test func theFrontendsOwnAddressIsReadTheSameWay() {
        #expect(MyLink(address: "/_my_redirect/logs?provider=supervisor") == MyLink(
            key: "logs",
            query: ["provider": "supervisor"]
        ))
        #expect(MyLink(address: "/_my_redirect/info/") == MyLink(key: "info"))
        #expect(MyLink(address: "/_my_redirect/info#top") == MyLink(key: "info"))
        #expect(MyLink(address: "/_my_redirect") == MyLink(key: ""))
        #expect(
            MyLinkResolver.resolve(address: "/_my_redirect/general", loadedComponents: [])?.address
                == "/config/general"
        )
    }

    @Test func parametersAreReadAsTheBrowserReadsThem() {
        #expect(MyLinkQuery.parse("a=1&b=two+words&c=caf%C3%A9&d&a=2&e=x=y&%zz=%4") == [
            "a": "2", "b": "two words", "c": "café", "d": "", "e": "x=y", "%zz": "%4",
        ])
        #expect(MyLinkQuery.parse("?a=1") == ["a": "1"])
        #expect(MyLinkQuery.parse("") == [:])
    }

    @Test func parametersAreWrittenAsTheBrowserWritesThem() {
        #expect(MyLinkQuery.string([
            (name: "service", value: "light.turn_on"),
            (name: "q", value: "a b&c=d/é*~"),
        ]) == "service=light.turn_on&q=a+b%26c%3Dd%2F%C3%A9*%7E")
    }

    // MARK: - Where a link leads

    @Test func aLinkLeadsToItsAddressWithItsParameters() {
        #expect(resolve("https://my.home-assistant.io/redirect/config_flow_start/?domain=hue") == .destination(
            MyLinkDestination(key: "config_flow_start", address: "/config/integrations/dashboard/add?domain=hue")
        ))
        #expect(
            resolve("https://my.home-assistant.io/redirect/brand/?brand=apple")?.address
                == "/config/integrations/dashboard/add?brand=apple"
        )
        #expect(
            resolve("https://my.home-assistant.io/redirect/integration/?domain=mqtt")?.address
                == "/config/integrations/integration?domain=mqtt"
        )
        #expect(
            resolve("https://my.home-assistant.io/redirect/developer_call_service/?service=light.turn_on")?.address
                == "/config/tools/action?service=light.turn_on"
        )
        #expect(resolve("https://my.home-assistant.io/redirect/lovelace_dashboards/")?.address
            == "/config/lovelace/dashboards")
        #expect(resolve("https://my.home-assistant.io/redirect/config_energy/")?.address == "/config/energy")
        #expect(resolve("https://my.home-assistant.io/redirect/profile_security/")?.address == "/profile/security")
    }

    @Test func aRedirectThatCarriesItsOwnQueryKeepsIt() {
        #expect(resolve("https://my.home-assistant.io/redirect/system_health/")?.address
            == "/config/repairs?dialog=system-health")
        #expect(resolve("https://my.home-assistant.io/redirect/supervisor_logs/")?.address
            == "/config/logs?provider=supervisor")
    }

    @Test func onlyWhatTheRedirectReadsIsHandedOnInItsOrder() {
        #expect(
            resolve("https://my.home-assistant.io/redirect/logs/?raw=1&utm=x&provider=core&level=")?.address
                == "/config/logs?provider=core&raw=1"
        )
        #expect(resolve("https://my.home-assistant.io/redirect/info/?anything=1")?.address == "/config/info")
        #expect(
            resolve("https://my.home-assistant.io/redirect/todo/?summary=Buy+milk+%26+eggs&add_item=1")?.address
                == "/todo?add_item=1&summary=Buy+milk+%26+eggs"
        )
    }

    @Test func aMissingOrEmptyRequiredParameterIsAnError() {
        let error = MyLinkResolution.failure(MyLinkFailure(kind: .urlError))
        #expect(resolve("https://my.home-assistant.io/redirect/config_flow_start/") == error)
        #expect(resolve("https://my.home-assistant.io/redirect/config_flow_start/?domain=") == error)
        #expect(resolve("https://my.home-assistant.io/redirect/oauth/?code=abc") == error)
    }

    @Test func theOAuthCallbackLeavesTheFrontend() {
        #expect(resolve("https://my.home-assistant.io/redirect/oauth/?code=abc&state=xyz") == .destination(
            MyLinkDestination(
                key: "oauth",
                address: "/auth/external/callback?code=abc&state=xyz",
                leavesFrontend: true
            )
        ))
    }

    @Test func anUnknownKeyIsNotSupported() {
        let failure = MyLinkResolution.failure(MyLinkFailure(kind: .notSupported))
        #expect(resolve("https://my.home-assistant.io/redirect/nope/") == failure)
        #expect(resolve("https://my.home-assistant.io/redirect/_change/") == failure)
        #expect(resolve("https://my.home-assistant.io/redirect/config/extra/") == failure)
        #expect(resolve("https://my.home-assistant.io/redirect/") == failure)
    }

    @Test func theCompanionAppLinkOpensTheAppsSettings() {
        #expect(resolve("https://my.home-assistant.io/redirect/companion_app/", loaded: []) == .appConfiguration)
    }

    @Test func aPageOfAnIntegrationThatIsNotLoadedIsRefused() {
        #expect(resolve("https://my.home-assistant.io/redirect/calendar/", loaded: []) == .failure(
            MyLinkFailure(kind: .noComponent, component: "calendar")
        ))
        #expect(
            resolve("https://my.home-assistant.io/redirect/calendar/", loaded: ["calendar"])?.address == "/calendar"
        )
        // The component is asked for before the parameters are read.
        #expect(resolve("https://my.home-assistant.io/redirect/blueprint_import/", loaded: []) == .failure(
            MyLinkFailure(kind: .noComponent, component: "blueprint")
        ))
    }

    @Test func aPageOfTheSupervisorIsRefusedWithItsOwnWords() {
        #expect(resolve("https://my.home-assistant.io/redirect/supervisor_store/", loaded: []) == .failure(
            MyLinkFailure(kind: .noSupervisor, component: "hassio")
        ))
    }

    @Test func aProtocolThatIsNotSetUpIsOfferedWithTheLinksDeviceAndBrand() {
        #expect(
            resolve("https://my.home-assistant.io/redirect/add_zigbee_device/?domain=hue&brand=philips", loaded: [])
                == .failure(MyLinkFailure(
                    kind: .noComponent,
                    component: "zha",
                    protocolSetup: MyLinkProtocolSetup(integration: "zha", domain: "hue", brand: "philips")
                ))
        )
        #expect(resolve("https://my.home-assistant.io/redirect/config_matter/", loaded: []) == .failure(
            MyLinkFailure(
                kind: .noComponent,
                component: "matter",
                protocolSetup: MyLinkProtocolSetup(integration: "matter")
            )
        ))
        #expect(
            resolve("https://my.home-assistant.io/redirect/config_mqtt/", loaded: [])
                == .failure(MyLinkFailure(kind: .noComponent, component: "mqtt"))
        )
    }

    @Test func aLinkToHACSLeadsToTheMarketplacesIntegration() {
        #expect(resolve("https://my.home-assistant.io/redirect/integration/?domain=hacs")?.address
            == "/config/integrations/integration?domain=marketplace")
    }

    @Test func anAppIsAddressedByItsSlugUnderEitherName() {
        #expect(resolve("https://my.home-assistant.io/redirect/supervisor_app/?app=core_ssh")?.address
            == "/config/app/core_ssh/info")
        #expect(resolve("https://my.home-assistant.io/redirect/supervisor_addon/?addon=core_ssh")?.address
            == "/config/app/core_ssh/info")
        // The old parameter is read under the new key too, and the other way round.
        #expect(resolve("https://my.home-assistant.io/redirect/supervisor_app/?addon=core_ssh")?.address
            == "/config/app/core_ssh/info")
        #expect(
            resolve(
                "https://my.home-assistant.io/redirect/supervisor_addon/?addon=a0d7b954_ssh"
                    + "&repository_url=https%3A%2F%2Fgithub.com%2Fhassio-addons%2Frepository"
            )?.address
                == "/config/app/a0d7b954_ssh/info?repository_url=https%3A%2F%2Fgithub.com%2Fhassio-addons%2Frepository"
        )
        #expect(resolve("https://my.home-assistant.io/redirect/supervisor_app/")
            == .failure(MyLinkFailure(kind: .urlError)))
        #expect(
            resolve("https://my.home-assistant.io/redirect/supervisor_app/?app=x&repository_url=javascript%3Aalert(1)")
                == .failure(MyLinkFailure(kind: .urlError))
        )
    }

    @Test func aBlueprintIsImportedFromACleanAddressOnly() {
        #expect(
            resolve(
                "https://my.home-assistant.io/redirect/blueprint_import/"
                    + "?blueprint_url=https%3A%2F%2Fgithub.com%2Fhome-assistant%2Fcore%2Fblob%2Fdev%2Fmotion_light.yaml"
            )?.address
                == "/config/blueprint/dashboard/import"
                + "?blueprint_url=https%3A%2F%2Fgithub.com%2Fhome-assistant%2Fcore%2Fblob%2Fdev%2Fmotion_light.yaml"
        )
        #expect(
            resolve("https://my.home-assistant.io/redirect/blueprint_import/?blueprint_url=javascript%3Aalert(1)")
                == .failure(MyLinkFailure(kind: .urlError))
        )
    }

    // MARK: - Who is shown the page

    @Test func theSettingsAreForAdministrators() {
        #expect(MyLinkDestination(key: "logs", address: "/config/logs?provider=supervisor").panel == "config")
        #expect(MyLinkDestination(key: "logs", address: "/config/logs?provider=supervisor").requiresAdmin)
        #expect(MyLinkDestination(key: "config", address: "/config/dashboard").requiresAdmin)
        #expect(MyLinkDestination(key: "profile", address: "/profile").requiresAdmin == false)
        #expect(MyLinkDestination(key: "energy", address: "/energy").requiresAdmin == false)
        #expect(MyLinkDestination(key: "x", address: "").panel == "")
    }

    // MARK: - Addresses a link may carry

    @Test func anAddressIsTakenWhenTheFrontendsCleaningLeavesItAsItIs() {
        for vector in MyLinkSanitizerVectors.all {
            #expect(MyLinkURLSanitizer.accepts(vector.value) == vector.isAccepted, "\(vector.value)")
            #expect(MyLinkParameterType.url.accepts(vector.value) == vector.isAccepted)
        }
    }

    @Test func whatWillNotBeCleanedIsBlank() {
        #expect(MyLinkURLSanitizer.sanitized("") == "about:blank")
        #expect(MyLinkURLSanitizer.sanitized("javascript:alert(1)") == "about:blank")
        #expect(MyLinkURLSanitizer.sanitized("https://example.com/a b") == "https://example.com/a%20b")
        #expect(MyLinkURLSanitizer.sanitized("https://example.com/a/../b") == "https://example.com/b")
        #expect(MyLinkURLSanitizer.sanitized(" /local/x ") == "/local/x")
        #expect(MyLinkURLSanitizer.sanitized("https://example.com/a&#65;&#x41;&#99999999999999999999999;") != "")
    }
}
