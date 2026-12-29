import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// How a selector, as the server writes it in a form's schema, is read.
struct SelectorTests {
    @Test func aLocationSaysWhetherItHasARadius() {
        #expect(HADashboardSelector(["location": [:]]) == .location(HADashboardLocationSelector()))
        #expect(HADashboardSelector(["location": ["radius": true, "radius_readonly": true, "icon": "mdi:radar"]])
            == .location(HADashboardLocationSelector(hasRadius: true, isRadiusReadOnly: true, icon: "mdi:radar")))
    }

    @Test func everySelectorOfTheFrontendHasAType() {
        let keys = HADashboardSelectorType.allCases.filter { $0 != .unknown }.map(\.rawValue)
        #expect(keys.count == 65)
        #expect(keys.contains("color_rgb"))
        #expect(keys.contains("ui_state_content"))
        #expect(HADashboardSelectorType(rawValue: "something_new") == nil)
    }

    @Test func everyTypeReadsIntoItsOwnCase() {
        for type in HADashboardSelectorType.allCases where type != .unknown {
            let selector = HADashboardSelector(type: type.rawValue, options: [:])
            #expect(selector.type == type, "\(type.rawValue) read as \(selector.type)")
        }
    }

    @Test func aSelectorWithNoOptionsIsRead() throws {
        let selector = try #require(HADashboardSelector(["boolean": [:]]))
        #expect(selector == .boolean)
        #expect(HADashboardSelector("text") == nil)
        #expect(HADashboardSelector([:]) == nil)
    }

    @Test func anUnknownSelectorKeepsWhatWasWritten() throws {
        let selector = try #require(HADashboardSelector(["hologram": ["depth": 3]]))
        #expect(selector == .unknown(type: "hologram", options: ["depth": 3]))
        #expect(selector.type == .unknown)
    }

    @Test func anEntitySelectorReadsItsFiltersAndTheDeprecatedOnes() throws {
        let selector = try #require(HADashboardSelector(["entity": [
            "multiple": true,
            "filter": [["domain": ["light", "switch"], "device_class": "outlet"], ["integration": "hue"]],
            "exclude_entities": ["light.hidden"],
        ]]))
        guard case let .entity(entity) = selector else {
            Issue.record("not an entity selector")
            return
        }
        #expect(entity.isMultiple)
        #expect(entity.filters.count == 2)
        #expect(entity.filters[0].domains == ["light", "switch"])
        #expect(entity.offers(
            entityId: "switch.a",
            deviceClass: "outlet",
            integration: nil,
            supportedFeatures: 0,
            unit: nil
        ))
        #expect(!entity.offers(
            entityId: "switch.a",
            deviceClass: nil,
            integration: "zha",
            supportedFeatures: 0,
            unit: nil
        ))
        #expect(entity.offers(
            entityId: "sensor.b",
            deviceClass: nil,
            integration: "hue",
            supportedFeatures: 0,
            unit: nil
        ))
        #expect(!entity.offers(
            entityId: "light.hidden",
            deviceClass: "outlet",
            integration: nil,
            supportedFeatures: 0,
            unit: nil
        ))

        let legacy = try #require(HADashboardSelector(["entity": ["domain": "climate"]]))
        guard case let .entity(legacyEntity) = legacy else {
            Issue.record("not an entity selector")
            return
        }
        #expect(legacyEntity.filters == [HADashboardEntitySelectorFilter(domains: ["climate"])])
    }

    @Test func aFilterNeedsOneOfTheFeatureSetsWhole() {
        let filter = HADashboardEntitySelectorFilter(supportedFeatures: [1, 6])
        #expect(filter.matches(entityId: "a.b", deviceClass: nil, integration: nil, supportedFeatures: 1, unit: nil))
        #expect(filter.matches(entityId: "a.b", deviceClass: nil, integration: nil, supportedFeatures: 6, unit: nil))
        #expect(!filter.matches(entityId: "a.b", deviceClass: nil, integration: nil, supportedFeatures: 4, unit: nil))
    }

    @Test func aNumberSelectorIsTypedWithoutBothEndsAndAnyStepHasNoStep() throws {
        let slider = HADashboardNumberSelector(["min": 0, "max": 100, "step": "any", "unit_of_measurement": "%"])
        #expect(!slider.isBox)
        #expect(slider.step == nil)
        #expect(!slider.isWhole)
        #expect(slider.unit == "%")
        #expect(HADashboardNumberSelector(["min": 0]).isBox)
        #expect(HADashboardNumberSelector(["min": 0, "max": 5, "mode": "box"]).isBox)
        #expect(HADashboardNumberSelector(["mode": "dial"]).mode == .unknown)
        #expect(HADashboardNumberSelector([:]).isWhole)
    }

    @Test func aSelectListsFewOptionsAndDropsDownMany() {
        let few = HADashboardSelectSelector(["options": ["a", "b"]])
        #expect(few.resolvedMode == .list)
        let many = HADashboardSelectSelector(["options": ["a", "b", "c", "d", "e", "f"]])
        #expect(many.resolvedMode == .dropdown)
        let custom = HADashboardSelectSelector(["options": ["a"], "custom_value": true, "mode": "list"])
        #expect(custom.resolvedMode == .dropdown)
        let box = HADashboardSelectSelector(["options": ["a"], "mode": "box"])
        #expect(box.resolvedMode == .box)
        #expect(
            HADashboardSelectSelector(["options": ["a"], "mode": "box", "multiple": true])
                .resolvedMode == .dropdown
        )
    }

    @Test func selectOptionsAreReadWhicheverWayTheyAreWritten() {
        let options = HADashboardSelectOption.options([
            "plain",
            ["value": "labelled", "label": "Labelled", "disabled": true],
            ["pair", "Pair"],
        ])
        #expect(options == [
            HADashboardSelectOption(value: "plain", label: "plain"),
            HADashboardSelectOption(value: "labelled", label: "Labelled", isDisabled: true),
            HADashboardSelectOption(value: "pair", label: "Pair"),
        ])
        #expect(HADashboardSelectOption.options(["b": "Bee", "a": "Ant"]).map(\.value) == ["a", "b"])
    }

    @Test func aColourTemperatureIsInMiredsUnlessSaidOtherwise() {
        let mired = HADashboardColorTempSelector([:])
        #expect(mired.unit == .mired)
        #expect(mired.minimum == 153)
        #expect(mired.maximum == 500)
        let kelvin = HADashboardColorTempSelector(["unit": "kelvin", "max": 6000])
        #expect(kelvin.minimum == 2000)
        #expect(kelvin.maximum == 6000)
    }

    @Test func aDurationsModeSaysWhetherItMayBeNegative() {
        #expect(HADashboardDurationSelector(["mode": "signed"]).allowNegative)
        #expect(!HADashboardDurationSelector(["mode": "positive", "allow_negative": true]).allowNegative)
        #expect(HADashboardDurationSelector(["allow_negative": true]).allowNegative)
        #expect(HADashboardDurationSelector([:]).enableSecond)
    }

    @Test func aChooseSelectorStartsOnItsFirstChoice() throws {
        let selector = try #require(HADashboardSelector(["choose": ["choices": [
            "number": ["selector": ["number": ["min": 5]]],
            "entity": ["selector": ["entity": [:]]],
        ]]]))
        #expect(selector.initialValue == ["active_choice": "entity", "entity": ""])
    }

    @Test func requiredSelectorsStartAsTheFrontendStartsThem() {
        #expect(HADashboardSelector.boolean.initialValue == false)
        #expect(HADashboardSelector.number(HADashboardNumberSelector(["min": 3])).initialValue == 3)
        #expect(HADashboardSelector.entity(HADashboardEntitySelector(["multiple": true])).initialValue == [])
        #expect(HADashboardSelector.select(HADashboardSelectSelector(["options": ["x", "y"]])).initialValue == "x")
        #expect(
            HADashboardSelector.duration(HADashboardDurationSelector()).initialValue
                == ["hours": 0, "minutes": 0, "seconds": 0]
        )
        #expect(HADashboardSelector.date.initialValue == nil)
    }

    @Test func vocabularyIsTheFrontends() {
        #expect(HADashboardTextSelectorType.allCases.map(\.rawValue) == [
            "number", "text", "search", "tel", "url", "email", "password", "date", "month", "week", "time",
            "datetime-local", "color", "unknown",
        ])
        #expect(HADashboardSelectSelectorMode.allCases.map(\.rawValue) == ["list", "dropdown", "box", "unknown"])
        #expect(HADashboardNumberSelectorMode.allCases.map(\.rawValue) == ["box", "slider", "unknown"])
        #expect(HADashboardColorTempUnit.allCases.map(\.rawValue) == ["kelvin", "mired", "unknown"])
        #expect(HADashboardFormFieldType.allCases.map(\.rawValue) == [
            "string", "integer", "float", "boolean", "select", "multi_select", "positive_time_period_dict",
            "constant", "divider", "grid", "expandable", "optional_actions", "unknown",
        ])
        #expect(HADashboardFormConditionOperator.allCases.map(\.rawValue) == [
            "eq", "not_eq", "in", "not_in", "exists", "not_exists", "unknown",
        ])
    }
}
