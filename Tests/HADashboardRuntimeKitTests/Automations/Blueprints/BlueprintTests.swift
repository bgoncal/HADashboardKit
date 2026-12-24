import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// Blueprints as `blueprint/list` and `blueprint/import` answer them, and the form that asks for
/// their inputs, against the frontend's `data/blueprint.ts` and `blueprint-generic-editor.ts`.
struct BlueprintTests {
    private let list: HADashboardValue = [
        "homeassistant/motion_light.yaml": [
            "metadata": [
                "name": "Motion-activated Light",
                "description": "Turn on a light when motion is detected.",
                "domain": "automation",
                "source_url": "https://github.com/home-assistant/core/blob/dev/motion_light.yaml",
                "author": "Home Assistant",
                "homeassistant": ["min_version": "2024.6.0"],
                "input": .object([
                    "motion_entity": [
                        "name": "Motion Sensor",
                        "selector": ["entity": ["filter": [["domain": ["binary_sensor"]]]]],
                    ],
                    "no_motion_wait": [
                        "name": "Wait time",
                        "description": "Time to leave the light on.",
                        "default": 120,
                        "selector": ["number": ["min": 0, "max": 3600]],
                    ],
                    "bare": .null,
                    "nothing": .object(["default": .null]),
                    "advanced": [
                        "name": "Advanced",
                        "icon": "mdi:cog",
                        "description": "Rarely needed.",
                        "collapsed": true,
                        "input": [
                            "transition": ["default": 2, "selector": .object(["number": .null])],
                            "note": ["name": "Note", "default": ""],
                        ],
                    ],
                ]),
            ],
        ],
        "community/broken.yaml": ["error": "Invalid blueprint"],
        "local/alarm.yaml": ["metadata": ["name": "Alarm", "domain": "automation"]],
    ]

    private var blueprints: [Blueprint] {
        Blueprint.list(from: list, domain: .automation)
    }

    private func motionLight() throws -> Blueprint {
        try #require(blueprints.first { $0.path == "homeassistant/motion_light.yaml" })
    }

    @Test func theListIsReadByName() {
        #expect(blueprints.map(\.name) == ["Alarm", "community/broken.yaml", "Motion-activated Light"])
        #expect(blueprints.map(\.id) == [
            "automation/local/alarm.yaml",
            "automation/community/broken.yaml",
            "automation/homeassistant/motion_light.yaml",
        ])
        #expect(Blueprint.list(from: .null, domain: .script).isEmpty)
    }

    @Test func aBlueprintTheServerCouldNotReadKeepsItsError() throws {
        let broken = try #require(blueprints.first { $0.path == "community/broken.yaml" })
        #expect(broken.error == "Invalid blueprint")
        #expect(broken.domain == .automation)
        #expect(broken.inputs.isEmpty)
    }

    @Test func theMetadataIsRead() throws {
        let blueprint = try motionLight()
        #expect(blueprint.error == nil)
        #expect(blueprint.domain == .automation)
        #expect(blueprint.description == "Turn on a light when motion is detected.")
        #expect(blueprint.author == "Home Assistant")
        #expect(blueprint.sourceURL == "https://github.com/home-assistant/core/blob/dev/motion_light.yaml")
        #expect(blueprint.minimumVersion == "2024.6.0")
    }

    @Test func inputsAndSectionsAreReadInTheOrderOfTheirKeys() throws {
        let blueprint = try motionLight()
        #expect(blueprint.entries.map(\.id) == ["advanced", "bare", "motion_entity", "no_motion_wait", "nothing"])
        #expect(blueprint.inputs.map(\.key) == [
            "note", "transition", "bare", "motion_entity", "no_motion_wait", "nothing",
        ])
        let section = try #require(blueprint.section("advanced"))
        #expect(section.title == "Advanced")
        #expect(section.icon == "mdi:cog")
        #expect(section.description == "Rarely needed.")
        #expect(section.isCollapsed)
        #expect(!section.hasRequiredInput)
        let wait = try #require(blueprint.input("no_motion_wait"))
        #expect(wait.title == "Wait time")
        #expect(wait.description == "Time to leave the light on.")
        #expect(wait.defaultValue == 120)
        #expect(wait.hasDefault)
        #expect(wait.selector == .number(HADashboardNumberSelector(["min": 0, "max": 3600])))
    }

    @Test func anInputHasADefaultWhenOneIsWrittenEvenNull() throws {
        let blueprint = try motionLight()
        let bare = try #require(blueprint.input("bare"))
        #expect(bare.title == "bare")
        #expect(!bare.hasDefault)
        #expect(bare.selector == nil)
        let nothing = try #require(blueprint.input("nothing"))
        #expect(nothing.hasDefault)
        #expect(nothing.defaultValue == nil)
        #expect(try #require(blueprint.input("motion_entity")).hasDefault == false)
    }

    @Test func theFormAsksEachInputBySelectorAndFoldsSections() throws {
        let fields = try motionLight().formFields
        #expect(fields.map(\.name) == ["advanced", "bare", "motion_entity", "no_motion_wait", "nothing"])
        // An input without a selector is a line of text, required without a default.
        #expect(fields[1].kind == .selector(.text(HADashboardTextSelector())))
        #expect(fields[1].isRequired)
        #expect(fields[2].isRequired)
        #expect(!fields[3].isRequired)
        #expect(fields[3].defaultValue == 120)
        #expect(!fields[4].isRequired)
        guard case let .expandable(children, title, icon, isExpanded, flatten) = fields[0].kind else {
            Issue.record("The section is not a part that folds away")
            return
        }
        #expect(children.map(\.name) == ["note", "transition"])
        #expect(title == "Advanced")
        #expect(icon == "mdi:cog")
        // Collapsed, and nothing in it has to be filled in.
        #expect(!isExpanded)
        // Its inputs' values are kept with the others'.
        #expect(flatten)
        #expect(fields[0].isFlattened)
    }

    @Test func aSectionWithAnInputToFillInIsOpen() {
        let blueprint = Blueprint(path: "a.yaml", value: [
            "metadata": [
                "name": "A",
                "domain": "script",
                "input": ["more": ["collapsed": true, "input": ["who": ["name": "Who"]]]],
            ],
        ], domain: .script)
        guard case let .expandable(_, title, _, isExpanded, _) = blueprint.formFields.first?.kind else {
            Issue.record("The section is not a part that folds away")
            return
        }
        #expect(title == "more")
        #expect(isExpanded)
        #expect(blueprint.domain == .script)
    }

    @Test func aSectionsConditionIsCombinedWithItsInputs() {
        let sectionVisible: HADashboardValue = ["field": "mode", "value": "advanced"]
        let inputVisible: HADashboardValue = ["field": "kind", "value": "light"]
        #expect(BlueprintInput.combine(nil, inputVisible) == inputVisible)
        #expect(BlueprintInput.combine(sectionVisible, nil) == sectionVisible)
        #expect(BlueprintInput.combine(sectionVisible, inputVisible) == [sectionVisible, inputVisible])
        #expect(BlueprintInput.combine(false, inputVisible) == false)
        #expect(BlueprintInput.combine(true, inputVisible) == inputVisible)
        #expect(BlueprintInput.combine(sectionVisible, false) == false)
        let blueprint = Blueprint(path: "a.yaml", value: [
            "metadata": [
                "name": "A",
                "input": [
                    "mode": ["default": "simple"],
                    "more": ["visible": sectionVisible, "input": ["speed": ["default": 1, "visible": inputVisible]]],
                ],
            ],
        ], domain: .automation)
        let section = blueprint.formFields[1]
        #expect(section.visible == sectionVisible)
        #expect(section.children.first?.visible == [sectionVisible, inputVisible])
    }

    @Test func theFormShowsDefaultsAndWritesOnlyWhatChanged() throws {
        let blueprint = try motionLight()
        let shown = blueprint.values(for: ["motion_entity": "binary_sensor.hall"])
        #expect(shown == [
            "motion_entity": "binary_sensor.hall", "no_motion_wait": 120, "transition": 2, "note": "",
        ])
        // Nothing changed: nothing more is written.
        #expect(blueprint.input(["motion_entity": "binary_sensor.hall"], changedTo: shown) == [
            "motion_entity": "binary_sensor.hall",
        ])
        var changed = shown
        changed["no_motion_wait"] = 60
        changed["transition"] = nil
        #expect(blueprint.input(["motion_entity": "binary_sensor.hall"], changedTo: changed) == [
            "motion_entity": "binary_sensor.hall", "no_motion_wait": 60, "transition": "",
        ])
    }

    @Test func theInputsStillToFillInAreNamed() throws {
        let blueprint = try motionLight()
        #expect(blueprint.missingInputs(in: [:]) == ["bare", "motion_entity"])
        #expect(blueprint.missingInputs(in: ["bare": "x", "motion_entity": "binary_sensor.hall"]).isEmpty)
    }

    @Test func theSourceIsToldFromTheAddress() {
        #expect(BlueprintSourceType(sourceURL: nil) == .local)
        #expect(BlueprintSourceType(sourceURL: "") == .local)
        #expect(BlueprintSourceType(sourceURL: "https://github.com/home-assistant/core/blob/dev/a.yaml")
            == .homeassistant)
        #expect(BlueprintSourceType(sourceURL: "https://community.home-assistant.io/t/x/1") == .community)
        #expect(BlueprintSourceType(sourceURL: "https://github.com/someone/repo/blob/main/a.yaml") == .community)
        #expect(BlueprintSourceType.allCases.map(\.rawValue) == ["local", "community", "homeassistant", "unknown"])
    }

    @Test func anImportIsRead() throws {
        let result = try #require(BlueprintImportResult([
            "suggested_filename": "someone/motion",
            "raw_data": "blueprint:\n  name: Motion\n",
            "exists": true,
            "blueprint": ["metadata": ["name": "Motion", "domain": "script", "source_url": "https://x.dev/a.yaml"]],
            "validation_errors": ["Requires at least Home Assistant 2030.1.0"],
        ]))
        #expect(result.suggestedFilename == "someone/motion")
        #expect(result.rawData == "blueprint:\n  name: Motion\n")
        #expect(result.exists)
        #expect(result.blueprint.name == "Motion")
        #expect(result.blueprint.domain == .script)
        #expect(result.blueprint.sourceURL == "https://x.dev/a.yaml")
        #expect(result.validationErrors == ["Requires at least Home Assistant 2030.1.0"])
        let fine = try #require(BlueprintImportResult(.object([
            "blueprint": ["metadata": ["name": "M"]], "validation_errors": .null,
        ])))
        #expect(fine.validationErrors == nil)
        #expect(!fine.exists)
        #expect(BlueprintImportResult(["raw_data": "x"]) == nil)
    }

    @Test func onlyGitHubAndHomeAssistantAddressesAreTrusted() {
        #expect(BlueprintImportResult.isTrusted(url: nil))
        #expect(BlueprintImportResult.isTrusted(url: ""))
        #expect(BlueprintImportResult.isTrusted(url: "https://github.com/home-assistant/core/blob/dev/a.yaml"))
        #expect(BlueprintImportResult.isTrusted(url: "https://gist.github.com/someone/abc"))
        #expect(BlueprintImportResult.isTrusted(url: "https://raw.githubusercontent.com/a/b/main/c.yaml"))
        #expect(BlueprintImportResult.isTrusted(url: "https://community.home-assistant.io/t/x/1"))
        #expect(BlueprintImportResult.isTrusted(url: "https://HOME-ASSISTANT.io/blueprints"))
        #expect(!BlueprintImportResult.isTrusted(url: "https://example.com/a.yaml"))
        #expect(!BlueprintImportResult.isTrusted(url: "https://notgithub.com/a.yaml"))
        #expect(!BlueprintImportResult.isTrusted(url: "not an address"))
    }

    @Test func aSearchReadsTheNameTheDescriptionAndTheAuthor() {
        let blueprint = Blueprint(
            path: "a.yaml", domain: .automation, name: "Motion light", description: "Turns a lamp on", author: "Alice"
        )
        #expect(blueprint.matches(""))
        #expect(blueprint.matches("light lamp"))
        #expect(blueprint.matches("alice"))
        #expect(!blueprint.matches("light bob"))
        #expect(!Blueprint(path: "a.yaml", domain: .automation, name: "Motion light").matches("yaml"))
    }

    @Test func theWordsFollowTheDomainAndTheSource() throws {
        let strings = AutomationsBlueprintStrings()
        #expect(strings.type(.automation) == "Automation")
        #expect(strings.type(.script) == "Script")
        #expect(strings.typePlural(.automation) == "automations")
        #expect(strings.typePlural(.script) == "scripts")
        #expect(strings.usedCount(0) == "Not in use")
        #expect(strings.usedCount(1) == "Used once")
        #expect(strings.usedCount(3) == "Used 3 times")
        #expect(try strings.source(of: motionLight()) == "By Home Assistant")
        #expect(strings.source(of: Blueprint(path: "a", domain: .script, name: "A")) == "By you")
        #expect(strings.source(of: Blueprint(path: "a", domain: .script, name: "A", sourceURL: "https://x.dev/a"))
            == "By the community")
        #expect(strings.source(of: Blueprint(
            path: "a", domain: .script, name: "A", sourceURL: "https://github.com/home-assistant/core/a"
        )) == "By Home Assistant")
    }
}
