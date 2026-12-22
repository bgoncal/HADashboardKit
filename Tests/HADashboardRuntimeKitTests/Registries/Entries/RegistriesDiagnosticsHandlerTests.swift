import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// What integrations hand out diagnostics for: `src/data/diagnostics.ts`.
struct RegistriesDiagnosticsHandlerTests {
    @Test func handlersAreReadAsTheServerListsThem() {
        let list = RegistriesDiagnosticsHandler.list(from: [
            ["domain": "hue", "handlers": ["config_entry": true, "device": true]],
            ["domain": "cast", "handlers": ["config_entry": true, "device": false]],
            ["domain": "met", "handlers": [:]],
            ["handlers": ["config_entry": true]],
        ])
        #expect(list == [
            RegistriesDiagnosticsHandler(domain: "hue", handlesConfigEntry: true, handlesDevice: true),
            RegistriesDiagnosticsHandler(domain: "cast", handlesConfigEntry: true),
            RegistriesDiagnosticsHandler(domain: "met"),
        ])
        let one = RegistriesDiagnosticsHandler(value: ["domain": "zha", "handlers": ["device": true]])
        #expect(one?.handlesDevice == true)
        #expect(one?.handlesConfigEntry == false)
    }

    @Test func theRequestsAndPathsAreTheFrontends() {
        #expect(RegistriesServerRequest.diagnosticsHandlers.command == "diagnostics/list")
        #expect(RegistriesServerRequest.diagnosticsHandler(domain: "hue").command == "diagnostics/get")
        #expect(RegistriesServerRequest.signPath(path: "/api/x").command == "auth/sign_path")
        #expect(RegistriesServerRequest.diagnosticsPath(entryId: "e", deviceId: "d")
            == "/api/diagnostics/config_entry/e/device/d")
        #expect(RegistriesDiagnosticsHandler.signedPath(from: ["path": "/api/x?authSig=abc"]) == "/api/x?authSig=abc")
        #expect(RegistriesDiagnosticsHandler.signedPath(from: .null) == nil)
    }
}
