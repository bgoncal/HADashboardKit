import Foundation
import HADashboardKit
@testable import HADashboardRuntimeKit
import Testing

/// What every visual editor promises: it shows what it knows and leaves the rest as it was written.
@MainActor
struct DashboardConfigFormTests {
    typealias Sample = DashboardConfigFormSamples.Sample

    /// Keys no form knows, beside what the sample says.
    private nonisolated static let strangers = DashboardConfigFormSamples.config(#"""
    {
      "mystery": {"deep": [1, null, {"a": null}]}, "nothing": null, "card_mod": {"style": "ha-card {}"},
      "features": [{"type": "custom:feature", "a": null}, {"type": "toggle", "b": 1}],
      "grid_options": {"columns": 6, "x": null}, "visibility": [{"condition": "moon"}]
    }
    """#)

    private let context = ServerFixtures.context()

    private func form(
        _ config: [String: HADashboardValue],
        _ kind: DashboardConfigFormKind = .card
    ) throws -> DashboardConfigForm {
        try DashboardConfigForms.make(kind, DashboardConfigFormSource(config: config, context: context)).get()
    }

    private func form(_ json: String, _ kind: DashboardConfigFormKind = .card) throws -> DashboardConfigForm {
        try form(DashboardConfigFormSamples.config(json), kind)
    }

    /// What the form writes once some of its fields say something else.
    private func edited(
        _ json: String,
        _ kind: DashboardConfigFormKind = .card,
        _ changes: [String: HADashboardValue]
    ) throws -> [String: HADashboardValue] {
        let form = try form(json, kind)
        var data = form.data
        for (key, value) in changes {
            data[key] = value.isNull ? nil : value
        }
        return form.applying(data)
    }

    private func value(_ json: String) -> [String: HADashboardValue] {
        DashboardConfigFormSamples.config(json)
    }

    /// The fields that hold a value in the form's own data.
    private static func leaves(_ fields: [HADashboardFormField]) -> [HADashboardFormField] {
        fields.flatMap { $0.isFlattened && !$0.children.isEmpty ? leaves($0.children) : [$0] }
    }

    private static func every(_ fields: [HADashboardFormField]) -> [HADashboardFormField] {
        fields.flatMap { [$0] + every($0.children) }
    }

    /// Another value a field could have.
    private static func other(than value: HADashboardValue?, for field: HADashboardFormField) -> HADashboardValue? {
        guard case let .selector(selector) = field.kind else {
            return nil
        }
        return switch selector {
        case .boolean: .bool(value?.boolValue != true)
        case .number: .number((value?.doubleValue ?? 1) + 1)
        case let .select(select):
            select.isMultiple ? .array([]) : select.options.map(\.value).first { $0 != value?.stringValue }
                .map(HADashboardValue.string)
        case .text, .icon, .entity, .uiColor, .theme, .template: "something.else"
        default: value == nil ? nil : .null
        }
    }

    // MARK: All of them

    @Test(arguments: DashboardConfigFormSamples.cards + DashboardConfigFormSamples.parts)
    func anUntouchedFormGivesBackWhatItRead(_ sample: Sample) throws {
        let config = DashboardConfigFormSamples.config(sample.json).merging(Self.strangers) { mine, _ in mine }
        let form = try form(config, sample.kind)
        #expect(form.applying(form.data) == config)
    }

    @Test(arguments: DashboardConfigFormSamples.cards + DashboardConfigFormSamples.parts)
    func aChangeLeavesEverythingElseAlone(_ sample: Sample) throws {
        let config = DashboardConfigFormSamples.config(sample.json).merging(Self.strangers) { mine, _ in mine }
        let form = try form(config, sample.kind)
        let leaves = form.tabs.flatMap { Self.leaves($0.fields) }
        let known = Set(leaves.map(\.name))
        // An old notation is written in the new one with the first change.
        let migrated = form.data
        for field in leaves {
            guard let other = Self.other(than: form.data[field.name], for: field) else {
                continue
            }
            var data = form.data
            data[field.name] = other.isNull ? nil : other
            let written = form.applying(data)
            for (key, value) in Self.strangers where key != field.name {
                #expect(written[key] == value, "\(field.name) changed \(key)")
            }
            // What the form only asks with never gets into the configuration.
            for key in written.keys where config[key] == nil && key != field.name && written[key] != migrated[key] {
                #expect(!known.contains(key) || Self.companions.contains(key), "\(field.name) added \(key)")
            }
        }
    }

    /// Keys a field writes beside or instead of its own.
    private static let companions: Set<String> = [
        "vertical", "severity", "segments", "show_current", "show_forecast", "action", "data", "target",
        // The lists a feature's "customize" switch starts.
        "actions", "commands", "controls", "effects", "fan_modes", "fan_speeds", "hvac_modes", "modes",
        "operation_modes", "options", "preset_modes", "sound_modes", "sources", "swing_horizontal_modes",
        "swing_modes",
    ]

    @Test(arguments: DashboardConfigFormSamples.cards + DashboardConfigFormSamples.parts)
    func everyFieldHasTheFrontendsWords(_ sample: Sample) throws {
        let form = try form(DashboardConfigFormSamples.config(sample.json), sample.kind)
        let words = DashboardConfigFormWords(form: form, words: .english)
        for field in Self.every(form.tabs.flatMap(\.fields)) where !field.name.isEmpty {
            // A note is its own text, a list of cards and a row of fields have no label over them.
            if case let .selector(.unknown(type: type, _)) = field.kind,
               [.info, .cards].contains(DashboardEditorSelectorType(rawValue: type)) {
                continue
            }
            if case .grid = field.kind {
                continue
            }
            // The frontend has no words for these two either, and shows none.
            if field.name == "stat_type" || (form.wordBase == "card.empty_state" && field.name == "icon_color") {
                continue
            }
            #expect(words.found(label: field) != nil, "\(form.wordBase) \(field.name)")
        }
    }

    @Test(arguments: DashboardConfigFormSamples.cards + DashboardConfigFormSamples.parts)
    func everyOptionHasTheFrontendsWords(_ sample: Sample) throws {
        let form = try form(DashboardConfigFormSamples.config(sample.json), sample.kind)
        let words = DashboardConfigFormWords(form: form, words: .english)
        for field in Self.every(form.tabs.flatMap(\.fields)) {
            guard case let .selector(.select(select)) = field.kind, let key = select.translationKey else {
                continue
            }
            for option in select.options where option.label == option.value {
                #expect(words.localize("\(key).options.\(option.value)") != nil, "\(key) \(option.value)")
            }
        }
    }

    @Test func everyCardHasAnEditorOrIsKnownToHaveNone() {
        let none: Set<DashboardCardType> = [
            .discoveredDevices, .entityFilter, .error, .homeSummary, .recoveryMode, .repairs, .starting,
            .toggleGroup, .unknown, .updates,
        ]
        for type in DashboardCardType.allCases {
            let source = DashboardConfigFormSource(config: ["type": .string(type.rawValue)], context: context)
            let problem = switch DashboardConfigForms.make(.card, source) {
            case .success: false
            case let .failure(problem): problem.reason == .noEditor(type: type.rawValue)
            }
            #expect(problem == none.contains(type), "\(type)")
        }
    }

    // MARK: Why there is only YAML

    @Test func aCustomCardHasNoEditor() {
        #expect(throws: DashboardConfigFormProblem(.noEditor(type: "custom:x"))) {
            try form(#"{"type": "custom:x"}"#)
        }
        #expect(throws: DashboardConfigFormProblem(.missingType)) { try form("{}") }
        #expect(throws: DashboardConfigFormProblem(.noEditor(type: "divider"))) {
            try form(#"{"type": "divider"}"#, .row)
        }
    }

    @Test func aValueAFieldCannotShowIsNamed() {
        #expect(throws: DashboardConfigFormProblem(.wrongType(key: "entity", expected: .string, value: [1]))) {
            try form(#"{"type": "tile", "entity": [1]}"#)
        }
        #expect(throws: DashboardConfigFormProblem.self) {
            try form(#"{"type": "entities", "entities": "light.ceiling"}"#)
        }
    }

    // MARK: Conversions

    @Test func aTilesOldKeysAreOnlyRenamedByAnEdit() throws {
        let json = #"{"type": "tile", "entity": "light.ceiling", "name": "Lamp", "hide_state": true, "x": null}"#
        let form = try form(json)
        #expect(form.data["primary"] == "Lamp")
        #expect(form.applying(form.data) == value(json))
        #expect(try edited(json, .card, ["icon": "mdi:lamp"]) == value(#"""
        {"type": "tile", "entity": "light.ceiling", "primary": "Lamp", "secondary": [], "icon": "mdi:lamp", "x": null}
        """#))
    }

    @Test func aTilesLayoutIsAFlag() throws {
        let json = #"{"type": "tile", "entity": "light.ceiling"}"#
        #expect(try edited(json, .card, ["content_layout": "vertical"])
            == value(#"{"type": "tile", "entity": "light.ceiling", "vertical": true}"#))
        #expect(try edited(#"{"type": "tile", "entity": "light.ceiling", "vertical": true}"#, .card, [
            "content_layout": "horizontal",
        ]) == value(json))
    }

    @Test func emptiedFeaturesAreLeftOut() throws {
        #expect(try edited(#"{"type": "tile", "features": [{"type": "toggle"}]}"#, .card, ["features": []])
            == value(#"{"type": "tile"}"#))
    }

    @Test func aButtonsHeightIsInPixels() throws {
        let json = #"{"type": "button", "icon_height": "40px"}"#
        #expect(try form(json).data["icon_height"] == "40")
        #expect(try edited(json, .card, ["icon_height": "52"])["icon_height"] == "52px")
        #expect(try edited(json, .card, ["icon_height": .null])["icon_height"] == nil)
    }

    @Test func aGaugeKeepsOneWayOfColouring() throws {
        let json = #"{"type": "gauge", "entity": "sensor.a", "severity": {"green": 1, "yellow": 2, "red": 3}}"#
        let segments = try edited(json, .card, ["color_mode": "segments"])
        #expect(segments["severity"] == nil)
        #expect(segments["segments"]?.arrayValue != nil)
        #expect(segments["color_mode"] == nil)
        let color = try edited(json, .card, ["color_mode": "color"])
        #expect(color["severity"] == nil)
        #expect(color["segments"] == nil)
    }

    @Test func aSensorsDetailIsOneOfTwoNumbers() throws {
        let json = #"{"type": "sensor", "entity": "sensor.a"}"#
        #expect(try edited(json, .card, ["detail": true])["detail"] == 2)
        #expect(try edited(json, .card, ["unit": "W"])["detail"] == nil)
    }

    @Test func aFeaturesListIsAskedWithASwitch() throws {
        let json = #"{"type": "climate-hvac-modes", "x": null}"#
        let form = try form(json, .feature)
        let toggle = try #require(form.tabs.first?.fields.first { $0.name.hasPrefix("customize") }?.name)
        let on = try edited(json, .feature, [toggle: true])
        #expect(on["hvac_modes"]?.arrayValue != nil)
        #expect(on[toggle] == nil)
        #expect(on["x"] == .null)
        let list = #"{"type": "climate-hvac-modes", "hvac_modes": ["heat"]}"#
        #expect(try edited(list, .feature, [toggle: false]) == value(#"{"type": "climate-hvac-modes"}"#))
    }

    @Test func anElementsButtonSpreadsItsAction() throws {
        let json = #"{"type": "service-button", "title": "A", "service": "light.toggle", "service_data": {"a": 1}}"#
        let form = try form(json, .element)
        #expect(form.data["performed"]?["perform_action"] == "light.toggle")
        #expect(try edited(json, .element, ["title": "B"])["service"] == "light.toggle")
        let changed = try edited(json, .element, [
            "performed": ["action": "perform-action", "perform_action": "light.turn_on"],
        ])
        #expect(changed == value(#"{"type": "service-button", "title": "A", "action": "light.turn_on"}"#))
    }

    /// `config-editor-actions.test.ts`: a card that limits its actions says so to the selector.
    @Test func aFieldPassesOnTheActionsItAllows() throws {
        func options(_ json: String) throws -> HADashboardValue? {
            let fields = try form(json).tabs.flatMap { Self.leaves($0.fields) }
            let field = fields.first { $0.name == "tap_action" }
            guard case let .selector(.uiAction(options))? = field?.kind else {
                return nil
            }
            return options
        }
        let area = try #require(try options(#"{"type": "area", "area": "kitchen"}"#))
        #expect(area["actions"]?.stringArrayValue?.contains("more-info") == false)
        let tile = try #require(try options(#"{"type": "tile", "entity": "light.a"}"#))
        #expect(tile["actions"] == nil)
        #expect(tile["default_action"] == "more-info")
    }

    // MARK: Badges

    /// `migrateEntityBadgeConfig` and `migrateStateLabelBadgeConfig`.
    @Test func anOldBadgeIsWrittenInTheNewNotation() throws {
        let name = DashboardConfigMigrations.defaultName
        let named = #"{"type": "entity", "entity": "light.a", "show_name": true, "x": null}"#
        #expect(try edited(named, .badge, ["color": "red"]) == [
            "type": "entity", "entity": "light.a", "label": name, "color": "red", "x": .null,
        ])
        let onlyName = #"{"type": "entity", "entity": "light.a", "show_name": true, "show_state": false}"#
        #expect(try edited(onlyName, .badge, ["color": "red"])["content"] == name)
        let minimal = #"{"entity": "light.a", "display_type": "minimal"}"#
        #expect(try edited(minimal, .badge, ["color": "red"])["content"] == [])
        let words = #"{"entity": "light.a", "name": "Lamp", "state_content": ["name", "state"]}"#
        #expect(try edited(words, .badge, ["color": "red"])["content"]
            == [["type": "text", "text": "Lamp"], ["type": "state"]])
        let empty = #"{"entity": "light.a", "state_content": []}"#
        #expect(try edited(empty, .badge, ["color": "red"])["content"] == [["type": "state"]])
        let label = #"{"type": "state-label", "entity": "light.a", "name": "Lamp"}"#
        #expect(try edited(label, .badge, ["color": "red"]) == [
            "type": "entity", "entity": "light.a", "label": "Lamp", "color": "red",
        ])
    }

    @Test func anAlertBadgeSaysWhichElementsItShows() throws {
        let json = #"{"type": "alert", "entity": "binary_sensor.smoke"}"#
        #expect(try form(json, .badge).data["displayed_elements"] == ["name", "icon"])
        let changed = try edited(json, .badge, ["displayed_elements": ["state"]])
        #expect(changed["show_name"] == false && changed["show_state"] == true && changed["show_icon"] == false)
        #expect(changed["displayed_elements"] == nil)
    }

    @Test func aBadgeWithoutAnEditorIsYAML() throws {
        for json in [#"{"type": "custom:x"}"#, #"{"type": "entity-filter"}"#, #"{"type": ""}"#] {
            #expect(throws: (any Error).self) { try form(json, .badge) }
        }
    }
}
