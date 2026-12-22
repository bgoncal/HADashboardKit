import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// An app's options as a form and as text (`supervisor-app-config.ts`, `supervisor-app-network.ts`,
/// `supervisor-app-audio.ts`).
struct AppOptionsSchemaTests {
    @Test func theFormShowsTheKindsTheFrontendsDoes() {
        #expect(AppOptionsSchema.formTypes == ["string", "select", "boolean", "integer", "float", "schema"])
        #expect(AppOptionsSchema.maskedNames == ["password", "secret", "token"])
        #expect(AppOptionsSchema.canShowForm([["name": "a", "type": "string"], ["name": "b", "type": "schema"]]))
        #expect(AppOptionsSchema.canShowForm([]))
        // An app that does not describe its options, or has one of another kind, is edited as text.
        #expect(!AppOptionsSchema.canShowForm(nil))
        #expect(!AppOptionsSchema.canShowForm([["name": "a", "type": "string"], ["name": "d", "type": "device"]]))
        #expect(!AppOptionsSchema.canShowForm([["name": "a"]]))
    }

    @Test func anEntryBecomesTheFieldTheFrontendMakesOfIt() {
        let form = AppOptionsSchema.form([
            ["name": "host", "type": "string", "required": true],
            ["name": "password", "type": "string"],
            ["name": "address", "type": "string", "format": "url"],
            ["name": "tags", "type": "string", "multiple": true],
            ["name": "level", "type": "select", "options": ["info", "debug"], "required": true],
            ["name": "ssl", "type": "boolean"],
            ["name": "port", "type": "integer"],
            ["name": "ratio", "type": "float"],
            ["name": "advanced", "type": "schema", "required": true, "schema": [
                ["name": "token", "type": "string"],
            ]],
            ["name": "logins", "type": "schema", "multiple": true, "schema": [
                ["name": "username", "type": "string", "required": true],
                ["name": "device", "type": "device"],
            ]],
            ["name": "serial", "type": "device"],
        ])
        #expect(form == [
            ["name": "host", "required": true, "selector": ["text": ["type": "text"]]],
            ["name": "password", "required": false, "selector": ["text": ["type": "password"]]],
            ["name": "address", "required": false, "selector": ["text": ["type": "url"]]],
            ["name": "tags", "required": false, "selector": [
                "select": ["options": .array([]), "multiple": true, "custom_value": true],
            ]],
            ["name": "level", "required": true, "selector": [
                "select": ["options": ["info", "debug"], "multiple": false],
            ]],
            ["name": "ssl", "required": false, "selector": ["boolean": .object([:])]],
            ["name": "port", "required": false, "selector": ["number": ["mode": "box"]]],
            ["name": "ratio", "required": false, "selector": ["number": ["mode": "box", "step": "any"]]],
            // A group folds away under its name; a list of groups is edited as objects.
            ["name": "advanced", "type": "expandable", "required": true, "schema": [
                ["name": "token", "required": false, "selector": ["text": ["type": "password"]]],
            ]],
            ["name": "logins", "required": false, "selector": ["object": [
                "multiple": true,
                "fields": [
                    "username": ["required": true, "selector": ["text": ["type": "text"]]],
                    "device": ["required": false, "selector": ["object": .object([:])]],
                ],
            ]]],
            // A kind with no selector stays as it came.
            ["name": "serial", "type": "device"],
        ])
        // What the form is made of reads as the forms' fields.
        #expect(HADashboardFormField.fields(.array(form)).map(\.name).count == 11)
    }

    @Test func theUnusedOptionalEntriesAreLeftOutUntilAskedFor() {
        let schema: [HADashboardValue] = [
            ["name": "host", "type": "string", "required": true],
            ["name": "cafile", "type": "string"],
            ["name": "debug", "type": "boolean"],
        ]
        #expect(AppOptionsSchema.used(schema, options: ["debug": true]).compactMap { $0["name"]?.stringValue }
            == ["host", "debug"])
        #expect(AppOptionsSchema.used(schema, options: [:]).count == 1)
    }

    @Test func optionsAreWrittenAsTextAndReadBack() {
        let options: [String: HADashboardValue] = [
            "logins": [["username": "ada", "password": "!secret mqtt_password"]], "port": 1883, "ssl": true,
        ]
        let text = AppOptionsSchema.text(of: options)
        #expect(AppOptionsSchema.options(fromText: text) == options)
        // YAML is read too, and a secret's reference written bare stays the reference.
        let yaml = "port: 1883\nssl: true\npassword: !secret mqtt_password\ntokens:\n  - !secret one\n  - two\n"
        #expect(AppOptionsSchema.options(fromText: yaml) == [
            "port": 1883, "ssl": true, "password": "!secret mqtt_password", "tokens": ["!secret one", "two"],
        ])
        #expect(AppOptionsSchema.options(fromText: "") == [:])
        #expect(AppOptionsSchema.options(fromText: "  \n") == [:])
        // What is not a mapping, or not YAML, is not options.
        #expect(AppOptionsSchema.options(fromText: "- a\n- b") == nil)
        #expect(AppOptionsSchema.options(fromText: "port: [1, 2") == nil)
        #expect(AppOptionsSchema.text(of: [:]) == "{\n\n}")
    }

    @Test func anAppsConfigurationIsRead() {
        let app = SupervisorApp(value: [
            "options": ["port": 1883], "schema": [["name": "port", "type": "integer"]],
            "network": .object(["1883/tcp": 1883, "8884/tcp": .null]),
            "network_description": ["8884/tcp": "WebSocket with SSL"], "audio": true, "audio_input": "mic",
            "translations": [
                "en": [
                    "configuration": [
                        "port": ["name": "Port", "description": "Where the broker listens."],
                        "customize": ["name": "Customize", "fields": ["folder": ["name": "Folder"]]],
                    ],
                    "network": ["1883/tcp": "Normal MQTT"],
                ],
                "pt": ["configuration": ["port": ["name": "Porta"]], "network": ["1883/tcp": "MQTT normal"]],
            ],
        ])
        #expect(app.options == ["port": 1883])
        #expect(app.schema?.count == 1)
        #expect(app.hasOptions)
        #expect(app.network == ["1883/tcp": 1883, "8884/tcp": nil])
        #expect(app.hasAudio)
        #expect(app.audioInput == "mic")
        #expect(app.audioOutput == nil)
        // A port says what it is for in the user's language, else in English, else as the app
        // describes it, else by its name.
        #expect(app.portDescription("1883/tcp", language: "pt") == "MQTT normal")
        #expect(app.portDescription("1883/tcp", language: "nl") == "Normal MQTT")
        #expect(app.portDescription("8884/tcp", language: "nl") == "WebSocket with SSL")
        #expect(app.portDescription("9001/tcp", language: "nl") == "9001/tcp")
        #expect(app.optionTranslation("port", language: "pt").name == "Porta")
        #expect(app.optionTranslation("port", language: "nl").description == "Where the broker listens.")
        #expect(app.optionTranslation("folder", path: ["customize"], language: "nl").name == "Folder")
        #expect(app.optionTranslation("made_up", language: "nl").name == nil)
        // An app with nothing to set.
        let bare = SupervisorApp(value: ["options": .object([:]), "schema": .null, "network": .null])
        #expect(!bare.hasOptions)
        #expect(bare.schema == nil)
        #expect(bare.network == nil)
        #expect(!bare.hasAudio)
    }

    @Test func theAudioDevicesAreReadAndTheDefaultIsSavedAsNothing() {
        let hardware: HADashboardValue = ["audio": ["input": ["b": "Mic B", "a": "Mic A"], "output": ["hdmi": "HDMI"]]]
        #expect(AppAudioDevice.list("input", from: hardware)
            == [AppAudioDevice(id: "a", name: "Mic A"), AppAudioDevice(id: "b", name: "Mic B")])
        #expect(AppAudioDevice.list("output", from: hardware) == [AppAudioDevice(id: "hdmi", name: "HDMI")])
        #expect(AppAudioDevice.list("input", from: .null).isEmpty)
        #expect(AppAudioDevice.defaultId == "default")
        #expect(AppAudioDevice.saved("default") == nil)
        #expect(AppAudioDevice.saved("hdmi") == "hdmi")
    }
}
