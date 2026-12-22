import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// The entity settings form against the frontend's `entity-registry-settings-editor`: its fields,
/// what it starts with, what `updateEntry` sends, and the rules around it.
struct RegistriesEntityEditorTests {
    private typealias Editor = RegistriesEntityEditor
    private typealias Fixtures = RegistriesEntityFixtures

    private func names(_ input: RegistriesEntityEditorInput) -> [String] {
        Editor.fields(input).map(\.name)
    }

    private func field(_ field: RegistriesEntityField, of input: RegistriesEntityEditorInput) -> HADashboardFormField? {
        Editor.fields(input).first { $0.name == field.rawValue }
    }

    private func options(_ field: RegistriesEntityField, of input: RegistriesEntityEditorInput) -> [String] {
        guard case let .selector(.select(select)) = self.field(field, of: input)?.kind else {
            return []
        }
        return select.options.map(\.value)
    }

    /// The form's values after the user changed some.
    private func data(
        _ input: RegistriesEntityEditorInput,
        _ changes: [RegistriesEntityField: HADashboardValue?]
    ) -> [String: HADashboardValue] {
        var data = Editor.data(of: input)
        for (field, value) in changes {
            data[field.rawValue] = value
        }
        return data
    }

    // MARK: - Vocabularies

    @Test func fieldsAreNamedOnce() {
        #expect(RegistriesEntityField.allCases.map(\.rawValue) == [
            "main_entity", "name", "icon", "switch_as", "device_class", "unit_of_measurement", "default_code",
            "calendar_color", "associated_zone", "precision", "entity_id", "area_id", "labels", "enabled",
            "visible", "visible_locked", "use_device_area", "use_device_area_forced", "unknown",
        ])
        #expect(RegistriesEntityRelatedDomain.allCases.map(\.rawValue) == [
            "automation", "script", "group", "scene", "unknown",
        ])
        #expect(RegistriesEntityRelatedDomain.listed.map(\.rawValue) == ["automation", "script", "group", "scene"])
        #expect(RegistriesScannerSourceType.allCases.map(\.rawValue) == [
            "router", "bluetooth", "bluetooth_le", "unknown",
        ])
        #expect(RegistriesScannerSourceType.scanners.map(\.rawValue) == ["router", "bluetooth", "bluetooth_le"])
        #expect(Editor.precisions == [0, 1, 2, 3, 4, 5, 6])
    }

    // MARK: - Fields

    @Test func aSensorOfADeviceHasItsUnitItsPrecisionAndItsDevicesArea() {
        let input = Fixtures.outsideTemperatureInput
        #expect(names(input) == [
            "main_entity", "name", "icon", "unit_of_measurement", "precision", "entity_id", "labels", "enabled",
            "visible", "visible_locked", "use_device_area", "use_device_area_forced", "area_id",
        ])
        #expect(options(.unitOfMeasurement, of: input) == ["K", "°C", "°F"])
        #expect(options(.precision, of: input) == ["default", "0", "1", "2", "3", "4", "5", "6"])
        #expect(field(.entityId, of: input)?.isRequired == true)
        #expect(field(.entityId, of: input)?.kind == .selector(.text(HADashboardTextSelector(prefix: "sensor.", autocomplete: "off"))))
        #expect(field(.labels, of: input)?.kind == .selector(.label(isMultiple: true)))
        #expect(Editor.data(of: input) == [
            "main_entity": true, "unit_of_measurement": "°C", "precision": "default",
            "entity_id": "outside_temperature", "labels": [], "enabled": true, "visible": true,
            "use_device_area": true, "use_device_area_forced": true,
        ])
    }

    @Test func anEntityWithNoDeviceHasItsAreaUnderItsId() {
        let input = Fixtures.input(
            Fixtures.gridPower,
            state: "8074",
            attributes: ["state_class": "measurement", "unit_of_measurement": "W", "device_class": "power"]
        )
        // No unit: the server said none the power could be converted to.
        #expect(names(input) == [
            "name", "icon", "precision", "entity_id", "area_id", "labels", "enabled", "visible", "visible_locked",
        ])
        #expect(Editor.data(of: input) == [
            "name": "Grid power", "precision": "default", "entity_id": "grid_power", "area_id": "utility_room",
            "labels": ["energy"], "enabled": true, "visible": true,
        ])
    }

    @Test func aUnitIsOfferedOnlyForWhatTheServerConverts() {
        let attributes: [String: HADashboardValue] = ["unit_of_measurement": "W", "device_class": "power"]
        let convertible = Fixtures.input(Fixtures.gridPower, attributes: attributes, convertibleUnits: ["W", "kW"])
        #expect(Editor.showsUnit(convertible))
        #expect(!Editor.showsUnit(Fixtures.input(Fixtures.gridPower, attributes: attributes, convertibleUnits: ["V"])))
        #expect(!Editor.showsUnit(Fixtures.input(Fixtures.gridPower, convertibleUnits: ["W", "kW"])))
        // A number has its unit before the entity id's other neighbours, as a sensor has.
        let number = Fixtures.input(
            ["entity_id": "number.target", "original_device_class": "temperature"],
            attributes: ["unit_of_measurement": "°C"],
            convertibleUnits: ["°C", "°F"]
        )
        #expect(names(number) == [
            "name", "icon", "unit_of_measurement", "entity_id", "area_id", "labels", "enabled", "visible",
            "visible_locked",
        ])
    }

    @Test func thePrecisionIsOfferedToSensorsThatAreNumbers() {
        #expect(Editor.showsPrecision(Fixtures.outsideTemperatureInput))
        // `isNumericSensorDeviceClass`, with neither a unit nor a state class.
        #expect(Editor.showsPrecision(Fixtures.input(["entity_id": "sensor.a", "original_device_class": "battery"])))
        #expect(!Editor.showsPrecision(Fixtures.input(["entity_id": "sensor.a", "original_device_class": "timestamp"])))
        #expect(!Editor.showsPrecision(Fixtures.input(["entity_id": "sensor.a"])))
        #expect(Editor.showsPrecision(Fixtures.input(["entity_id": "sensor.a"], attributes: ["state_class": "total"])))
        #expect(Editor.showsPrecision(Fixtures.input(["entity_id": "sensor.a"], attributes: ["unit_of_measurement": "x"])))
        #expect(!Editor.showsPrecision(Fixtures.input(
            ["entity_id": "number.a", "original_device_class": "battery"],
            attributes: ["unit_of_measurement": "%"]
        )))
    }

    @Test func eachPrecisionIsCalledByTheEntitysOwnReading() {
        let labels = Editor.precisionOptions(Fixtures.outsideTemperatureInput) { reading, decimals in
            "\(reading)/\(decimals.map(String.init) ?? "-")"
        }.map(\.label)
        // `precision_default` with the integration's suggestion, then `PRECISIONS`.
        #expect(labels == [
            "Default (15.6/1)", "15.6/0", "15.6/1", "15.6/2", "15.6/3", "15.6/4", "15.6/5", "15.6/6",
        ])
        // A state that is no number is written as zero.
        let unknown = Fixtures.input(Fixtures.gridPower, state: "unavailable")
        #expect(Editor.precisionOptions(unknown) { reading, decimals in
            "\(reading)/\(decimals.map(String.init) ?? "-")"
        }.first?.label == "Default (0.0/0)")
        // In the device's format: a point or a comma.
        #expect(["15.60", "15,60"].contains(Editor.number(15.6, decimals: 2)))
    }

    @Test func aCoverPicksItsTypeAmongTheFrontendsClasses() {
        let input = Fixtures.input(Fixtures.livingRoomWindow, deviceName: "Living Room Window")
        #expect(names(input).contains("device_class"))
        #expect(Editor.deviceClassOptions(input).map(\.label) == [
            "Default (Blind)", "Awning", "Blind", "Curtain", "Damper", "Door", "Garage door", "Gate", "Shade",
            "Shutter", "Window",
        ])
        #expect(Editor.deviceClassOptions(input).map(\.value) == [
            "default", "awning", "blind", "curtain", "damper", "door", "garage", "gate", "shade", "shutter", "window",
        ])
        #expect(Editor.data(of: input)["device_class"] == "default")
    }

    @Test func aBinarySensorHasTheClassesOfItsKindFirst() {
        let input = Fixtures.input(Fixtures.frontDoor)
        #expect(Editor.deviceClassOptions(input).map(\.value) == [
            "default",
            // Related: the group of `OVERRIDE_DEVICE_CLASSES.binary_sensor` a door is in, by name.
            "door", "garage_door", "opening", "window",
            // The others, by name.
            "battery", "battery_charging", "carbon_monoxide", "cold", "connectivity", "gas", "glass_break", "heat",
            "light", "lock", "moisture", "motion", "moving", "occupancy", "plug", "power", "presence", "problem",
            "running", "safety", "smoke", "sound", "tamper", "update", "vibration",
        ])
        #expect(Editor.deviceClassOptions(input).first?.label == "Default (Door)")
        // With nothing said by its integration, the default is the domain's name.
        let plain = Fixtures.input(Fixtures.sunSolarRising, deviceName: "Sun")
        #expect(Editor.deviceClassOptions(plain).first?.label == "Default (Binary sensor)")
        #expect(Editor.deviceClassOptions(plain).count == 30)
    }

    @Test func aTemplateBinarySensorSetUpFromTheInterfaceHasNoTypeHere() {
        #expect(Editor.showsDeviceClass(Fixtures.input(Fixtures.frontDoor)))
        let fromInterface = Fixtures.input(Fixtures.frontDoor.merging(["config_entry_id": "01TEMPLATE"]))
        #expect(!Editor.showsDeviceClass(fromInterface))
        #expect(!Editor.showsDeviceClass(Fixtures.input(Fixtures.openableLock)))
    }

    @Test func theClassesAreTheFrontendsOverrideDeviceClasses() {
        #expect(EntityTypeOptions.classes[.cover] == [
            ["awning", "blind", "curtain", "damper", "door", "garage", "gate", "shade", "shutter", "window"],
        ])
        #expect(EntityTypeOptions.classes[.binarySensor] == [
            ["lock"],
            ["window", "door", "garage_door", "opening"],
            ["battery", "battery_charging"],
            ["cold", "gas", "heat"],
            ["running", "motion", "moving", "occupancy", "presence", "vibration"],
            ["power", "plug", "light"],
            ["smoke", "safety", "glass_break", "sound", "problem", "tamper", "carbon_monoxide", "moisture"],
            ["connectivity"],
            ["update"],
        ])
        #expect(EntityTypeOptions.classes.count == 2)
    }

    @Test func theClassesAreCalledAsTheFrontendCallsThem() {
        // `ui.dialogs.entity_registry.editor.device_classes` of `en.json`.
        let english: [String: [String: String]] = [
            "binary_sensor": [
                "door": "Door", "garage_door": "Garage door", "window": "Window", "opening": "Opening",
                "battery": "Battery", "battery_charging": "Battery charging", "carbon_monoxide": "Carbon monoxide",
                "cold": "Cold", "connectivity": "Connectivity", "gas": "Gas", "glass_break": "Glass break",
                "heat": "Heat", "light": "Light", "lock": "Lock", "moisture": "Moisture", "motion": "Motion",
                "moving": "Moving", "occupancy": "Occupancy", "plug": "Plug", "power": "Power",
                "presence": "Presence", "problem": "Problem", "running": "Running", "safety": "Safety",
                "smoke": "Smoke", "sound": "Sound", "tamper": "Tamper", "update": "Update", "vibration": "Vibration",
            ],
            "cover": [
                "door": "Door", "garage": "Garage door", "gate": "Gate", "window": "Window", "shade": "Shade",
                "awning": "Awning", "blind": "Blind", "curtain": "Curtain", "damper": "Damper", "shutter": "Shutter",
            ],
            "switch": ["outlet": "Outlet"],
        ]
        let strings = RegistriesEntityStrings()
        for (domain, classes) in english {
            for (deviceClass, name) in classes {
                #expect(strings.deviceClassName(domain, deviceClass) == name)
            }
        }
        #expect(Set(english["cover"]?.keys.map { $0 } ?? []) == Set((EntityTypeOptions.classes[.cover] ?? []).joined()))
        #expect(
            Set(english["binary_sensor"]?.keys.map { $0 } ?? [])
                == Set((EntityTypeOptions.classes[.binarySensor] ?? []).joined())
        )
    }

    @Test func aLockAndAnAlarmPanelHaveADefaultCode() {
        let lock = Fixtures.input(Fixtures.openableLock, state: "locked")
        #expect(names(lock) == [
            "name", "icon", "default_code", "entity_id", "area_id", "labels", "enabled", "visible", "visible_locked",
        ])
        #expect(field(.defaultCode, of: lock)?.kind == .selector(.text(HADashboardTextSelector(type: .password))))
        #expect(names(Fixtures.input(Fixtures.securityAlarm)).contains("default_code"))
        #expect(!names(Fixtures.input(Fixtures.gridPower)).contains("default_code"))
    }

    @Test func aSwitchIsShownAsASwitchOrAnOutlet() {
        let input = Fixtures.input(Fixtures.decorativeLights, deviceName: "Decorative Lights")
        #expect(names(input).prefix(4) == ["main_entity", "name", "icon", "switch_as"])
        #expect(options(.switchAs, of: input) == ["switch", "outlet"])
        #expect(Editor.data(of: input)["switch_as"] == "switch")
        let outlet = Fixtures.input(Fixtures.decorativeLights.merging(["device_class": "outlet"]))
        #expect(Editor.data(of: outlet)["switch_as"] == "outlet")
    }

    @Test func aCalendarHasAColourAndAScannedTrackerAZone() {
        let calendar = Fixtures.input(["entity_id": "calendar.family", "options": ["calendar": ["color": "teal"]]])
        #expect(names(calendar).contains("calendar_color"))
        #expect(Editor.data(of: calendar)["calendar_color"] == "teal")

        let entry: HADashboardValue = ["entity_id": "device_tracker.phone"]
        let scanned = Fixtures.input(entry, attributes: ["source_type": "router"])
        #expect(names(scanned).contains("associated_zone"))
        #expect(Editor.data(of: scanned)["associated_zone"] == "zone.home")
        #expect(!names(Fixtures.input(entry, attributes: ["source_type": "gps"])).contains("associated_zone"))
        #expect(names(Fixtures.input(entry, attributes: ["source_type": "bluetooth_le"])).contains("associated_zone"))
    }

    @Test func fieldsAreCalledAndExplainedAsInTheFrontend() {
        let strings = RegistriesStrings()
        let input = Fixtures.input(Fixtures.outsideTemperatureBattery, deviceName: "Outside Temperature")
        var withArea = input
        withArea.deviceAreaName = "Garden"
        let labels = Editor.labels(withArea, strings: strings)
        #expect(labels["main_entity"] == "Main entity of the device (Outside Temperature)")
        #expect(labels["name"] == "Name")
        #expect(labels["icon"] == "Icon")
        #expect(labels["switch_as"] == "Show as")
        #expect(labels["device_class"] == "Type")
        #expect(labels["unit_of_measurement"] == "Unit of measurement")
        #expect(labels["precision"] == "Display precision")
        #expect(labels["default_code"] == "Default code")
        #expect(labels["entity_id"] == "Entity ID")
        #expect(labels["area_id"] == "Area")
        #expect(labels["labels"] == "Labels")
        #expect(labels["enabled"] == "Enabled")
        #expect(labels["visible"] == "Visible")
        #expect(labels["visible_locked"] == "Visible")
        #expect(labels["use_device_area"] == "Use device area (Garden)")
        #expect(Editor.labels(input, strings: strings)["use_device_area"] == "Use device area")

        let helpers = Editor.helpers(input, strings: strings)
        #expect(helpers["main_entity"] == "Represents the device's main function and has no separate name.")
        #expect(helpers["enabled"] == "Disabled entities will not be added to Home Assistant.")
        #expect(helpers["visible"]?.hasPrefix("Hidden entities will not be included in auto-populated") == true)
        #expect(helpers["use_device_area"] == "You can change the device area in the device settings")
        #expect(
            helpers["use_device_area_forced"]
                == "A main entity always uses the area of its device. You can change the device area in the device "
                + "settings."
        )
    }

    // MARK: - Enabled and visible

    @Test func whoDisabledOrHidAnEntityDecidesWhatCanBeChanged() {
        let strings = RegistriesStrings()
        let byIntegration = Fixtures.input(Fixtures.sunSolarRising, state: nil, deviceName: "Sun")
        #expect(Editor.canChangeEnabled(byIntegration))
        #expect(Editor.disabledCause(byIntegration) == nil)
        #expect(field(.enabled, of: byIntegration)?.isDisabled == false)
        #expect(Editor.data(of: byIntegration)["enabled"] == false)

        let byDevice = Fixtures.input(Fixtures.sunSolarRising.merging(["disabled_by": "device"]), state: nil)
        #expect(!Editor.canChangeEnabled(byDevice))
        #expect(Editor.disabledCause(byDevice) == .device)
        #expect(field(.enabled, of: byDevice)?.isDisabled == true)
        #expect(
            Editor.helpers(byDevice, strings: strings)["enabled"]
                == "Cannot change status. Disabled by Device.\nDisabled entities will not be added to Home Assistant."
        )

        var deviceDisabled = Fixtures.input(Fixtures.outsideTemperature, deviceName: "Outside Temperature")
        deviceDisabled.isDeviceDisabled = true
        #expect(!Editor.canChangeEnabled(deviceDisabled))

        let hidden = Fixtures.input(Fixtures.gridPower.merging(["hidden_by": "integration"]))
        #expect(Editor.hiddenCause(hidden) == .integration)
        #expect(Editor.helpers(hidden, strings: strings)["visible"]?.hasPrefix("Hidden by Integration.\n") == true)
        #expect(Editor.data(of: hidden)["visible"] == false)
        #expect(Editor.hiddenCause(Fixtures.input(Fixtures.gridPower.merging(["hidden_by": "user"]))) == nil)
    }

    @Test func aDisabledEntityShowsAVisibleSwitchThatIsOffAndLocked() {
        let input = Fixtures.input(Fixtures.gridPower)
        let visible = field(.visible, of: input)
        let locked = field(.visibleLocked, of: input)
        #expect(locked?.isDisabled == true)
        let enabled = Editor.data(of: input)
        #expect(HADashboardFormVisibility.isVisible(visible?.visible, data: enabled))
        #expect(!HADashboardFormVisibility.isVisible(locked?.visible, data: enabled))
        let disabled = data(input, [.enabled: false])
        #expect(!HADashboardFormVisibility.isVisible(visible?.visible, data: disabled))
        #expect(HADashboardFormVisibility.isVisible(locked?.visible, data: disabled))
        // `.checked = !disabledBy && !hiddenBy`: the locked switch has no value, so it is off.
        #expect(disabled["visible_locked"] == nil)
    }

    @Test func theWarningOverTheFormSaysWhyAnEntityHasNoState() {
        #expect(Editor.status(Fixtures.outsideTemperatureInput) == nil)
        #expect(Editor.status(Fixtures.input(Fixtures.gridPower, state: nil)) == .unavailable)
        #expect(Editor.status(Fixtures.input(Fixtures.sunSolarRising, state: nil)) == .disabled(canEnable: true))
        let byUser = Fixtures.input(Fixtures.sunSolarRising.merging(["disabled_by": "user"]), state: nil)
        #expect(Editor.status(byUser) == .disabled(canEnable: true))
        let byEntry = Fixtures.input(Fixtures.sunSolarRising.merging(["disabled_by": "config_entry"]), state: nil)
        #expect(Editor.status(byEntry) == .disabled(canEnable: false))
        var deviceDisabled = Fixtures.input(Fixtures.sunSolarRising, state: nil, deviceName: "Sun")
        deviceDisabled.isDeviceDisabled = true
        #expect(Editor.status(deviceDisabled) == .deviceDisabled)
        // `_enableEntry`.
        #expect(Editor.enableRequest(deviceDisabled).data == .object([
            "entity_id": "binary_sensor.sun_solar_rising", "disabled_by": .null,
        ]))
    }

    // MARK: - What is sent

    @Test func anUntouchedFormSendsWhatTheFrontendAlwaysSends() {
        // `updateEntry`: name, icon, area_id, labels and new_entity_id are in every update.
        #expect(Editor.changes(Fixtures.outsideTemperatureInput, data: Editor.data(of: Fixtures.outsideTemperatureInput)) == [
            "name": .null, "icon": .null, "area_id": .null, "labels": [],
            "new_entity_id": "sensor.outside_temperature",
        ])
        let grid = Fixtures.input(Fixtures.gridPower, attributes: ["unit_of_measurement": "W"])
        #expect(Editor.changes(grid, data: Editor.data(of: grid)) == [
            "name": .null, "icon": .null, "area_id": "utility_room", "labels": ["energy"],
            "new_entity_id": "sensor.grid_power",
        ])
        let request = Editor.request(grid, data: Editor.data(of: grid))
        #expect(request.command == "config/entity_registry/update")
        #expect(request.data == .object([
            "entity_id": "sensor.grid_power", "name": .null, "icon": .null, "area_id": "utility_room",
            "labels": ["energy"], "new_entity_id": "sensor.grid_power",
        ]))
    }

    @Test func nameIconIdAreaAndLabelsAreSentAsTyped() {
        let input = Fixtures.input(Fixtures.gridPower)
        let changes = Editor.changes(input, data: data(input, [
            .name: " Mains ", .icon: " mdi:flash ", .entityId: "mains_power ", .areaId: "kitchen",
            .labels: ["energy", "critical"],
        ]))
        #expect(changes == [
            "name": "Mains", "icon": "mdi:flash", "area_id": "kitchen", "labels": ["energy", "critical"],
            "new_entity_id": "sensor.mains_power",
        ])
        // A name emptied, or typed as the integration has it, goes back to the integration's.
        #expect(Editor.changes(input, data: data(input, [.name: nil]))["name"] == .null)
        #expect(Editor.changes(input, data: data(input, [.name: "Grid power"]))["name"] == .null)
        #expect(Editor.changes(input, data: data(input, [.areaId: nil]))["area_id"] == .null)
        // A name the user gave before is sent again.
        let named = Fixtures.input(Fixtures.gridPower.merging(["name": "Mains"]))
        #expect(Editor.data(of: named)["name"] == "Mains")
        #expect(Editor.changes(named, data: Editor.data(of: named))["name"] == "Mains")
    }

    @Test func disablingAndHidingAreSentAsTheUsers() {
        let input = Fixtures.input(Fixtures.gridPower)
        #expect(Editor.changes(input, data: data(input, [.enabled: false]))["disabled_by"] == "user")
        #expect(Editor.changes(input, data: data(input, [.visible: false]))["hidden_by"] == "user")
        #expect(Editor.changes(input, data: Editor.data(of: input))["disabled_by"] == nil)
        #expect(Editor.changes(input, data: Editor.data(of: input))["hidden_by"] == nil)

        let disabled = Fixtures.input(Fixtures.sunSolarRising, state: nil, deviceName: "Sun")
        #expect(Editor.changes(disabled, data: data(disabled, [.enabled: true]))["disabled_by"] == .null)
        // Left as its integration has it, nothing is said of it.
        #expect(Editor.changes(disabled, data: Editor.data(of: disabled))["disabled_by"] == nil)

        let hidden = Fixtures.input(Fixtures.gridPower.merging(["hidden_by": "integration"]))
        #expect(Editor.changes(hidden, data: data(hidden, [.visible: true]))["hidden_by"] == .null)
    }

    @Test func theTypeIsSentOnlyWhenItChanged() {
        let input = Fixtures.input(Fixtures.livingRoomWindow, deviceName: "Living Room Window")
        #expect(Editor.changes(input, data: Editor.data(of: input))["device_class"] == nil)
        #expect(Editor.changes(input, data: data(input, [.deviceClass: "curtain"]))["device_class"] == "curtain")
        let curtain = Fixtures.input(Fixtures.livingRoomWindow.merging(["device_class": "curtain"]))
        #expect(Editor.data(of: curtain)["device_class"] == "curtain")
        #expect(Editor.changes(curtain, data: Editor.data(of: curtain))["device_class"] == nil)
        #expect(Editor.changes(curtain, data: data(curtain, [.deviceClass: "default"]))["device_class"] == .null)
    }

    @Test func aSwitchMadeAnOutletIsSentAsItsDeviceClass() {
        // `_switchAsDomainChanged`: the class picked, `null` when it is what the integration says.
        let input = Fixtures.input(Fixtures.decorativeLights)
        #expect(Editor.changes(input, data: Editor.data(of: input))["device_class"] == nil)
        #expect(Editor.changes(input, data: data(input, [.switchAs: "outlet"]))["device_class"] == "outlet")
        let outlet = Fixtures.input(Fixtures.decorativeLights.merging(["device_class": "outlet"]))
        #expect(Editor.changes(outlet, data: Editor.data(of: outlet))["device_class"] == nil)
        #expect(Editor.changes(outlet, data: data(outlet, [.switchAs: "switch"]))["device_class"] == "switch")
        let born = Fixtures.input(Fixtures.decorativeLights.merging(["original_device_class": "outlet"]))
        #expect(Editor.changes(born, data: data(born, [.switchAs: "switch"]))["device_class"] == "switch")
        let overridden = Fixtures.input(Fixtures.decorativeLights.merging([
            "original_device_class": "outlet", "device_class": "switch",
        ]))
        #expect(Editor.changes(overridden, data: data(overridden, [.switchAs: "outlet"]))["device_class"] == .null)
    }

    @Test func aSensorsUnitAndPrecisionAreSentAmongItsOptions() {
        let input = Fixtures.outsideTemperatureInput
        let precision = Editor.changes(input, data: data(input, [.precision: "2"]))
        #expect(precision["options_domain"] == "sensor")
        #expect(precision["options"] == ["suggested_display_precision": 1, "display_precision": 2])
        let unit = Editor.changes(input, data: data(input, [.unitOfMeasurement: "°F"]))
        #expect(unit["options_domain"] == "sensor")
        #expect(unit["options"] == ["suggested_display_precision": 1, "unit_of_measurement": "°F"])
        let both = Editor.changes(input, data: data(input, [.unitOfMeasurement: "K", .precision: "0"]))
        #expect(both["options"] == [
            "suggested_display_precision": 1, "unit_of_measurement": "K", "display_precision": 0,
        ])
        let untouched = Editor.changes(input, data: Editor.data(of: input))
        #expect(untouched["options_domain"] == nil)
        #expect(untouched["options"] == nil)

        // A precision the user had picked, taken back to the default, is sent as `null`.
        let picked = Fixtures.input(
            Fixtures.outsideTemperature.merging(["options": ["sensor": ["display_precision": 3]]]),
            state: "15.6",
            attributes: ["unit_of_measurement": "°C"]
        )
        #expect(Editor.data(of: picked)["precision"] == "3")
        #expect(Editor.changes(picked, data: data(picked, [.precision: "default"]))["options"] == .object([
            "display_precision": .null,
        ]))

        let number = Fixtures.input(
            ["entity_id": "number.target", "original_device_class": "temperature"],
            attributes: ["unit_of_measurement": "°C"],
            convertibleUnits: ["°C", "°F"]
        )
        let numberUnit = Editor.changes(number, data: data(number, [.unitOfMeasurement: "°F"]))
        #expect(numberUnit["options_domain"] == "number")
        #expect(numberUnit["options"] == ["unit_of_measurement": "°F"])
    }

    @Test func aDefaultCodeIsSentAmongTheOptionsOfALockOrAnAlarmPanel() {
        let lock = Fixtures.input(Fixtures.openableLock, state: "locked")
        let set = Editor.changes(lock, data: data(lock, [.defaultCode: "1234"]))
        #expect(set["options_domain"] == "lock")
        #expect(set["options"] == ["default_code": "1234"])
        #expect(Editor.changes(lock, data: Editor.data(of: lock))["options"] == nil)

        let coded = Fixtures.input(Fixtures.openableLock.merging(["options": ["lock": ["default_code": "1234"]]]))
        #expect(Editor.data(of: coded)["default_code"] == "1234")
        #expect(Editor.changes(coded, data: Editor.data(of: coded))["options"] == nil)
        #expect(Editor.changes(coded, data: data(coded, [.defaultCode: ""]))["options"] == .object(["default_code": .null]))

        let alarm = Fixtures.input(Fixtures.securityAlarm)
        let alarmSet = Editor.changes(alarm, data: data(alarm, [.defaultCode: "0000"]))
        #expect(alarmSet["options_domain"] == "alarm_control_panel")
        #expect(alarmSet["options"] == ["default_code": "0000"])
    }

    @Test func aLocksCodeIsCheckedAgainstTheFormatItsStateAsksFor() {
        let lock = Fixtures.input(Fixtures.openableLock, attributes: ["code_format": "^\\d{4}$"])
        #expect(!Editor.isDefaultCodeInvalid(lock, data: data(lock, [.defaultCode: "1234"])))
        #expect(Editor.isDefaultCodeInvalid(lock, data: data(lock, [.defaultCode: "12a4"])))
        #expect(!Editor.isDefaultCodeInvalid(lock, data: Editor.data(of: lock)))
        let free = Fixtures.input(Fixtures.openableLock)
        #expect(!Editor.isDefaultCodeInvalid(free, data: data(free, [.defaultCode: "anything"])))
        // The frontend checks a lock's code only.
        let alarm = Fixtures.input(Fixtures.securityAlarm, attributes: ["code_format": "^\\d{4}$"])
        #expect(!Editor.isDefaultCodeInvalid(alarm, data: data(alarm, [.defaultCode: "12a4"])))
    }

    @Test func aCalendarsColourAndATrackersZoneAreSentAsOptions() {
        let calendar = Fixtures.input(["entity_id": "calendar.family", "options": ["calendar": ["color": "teal"]]])
        let recolored = Editor.changes(calendar, data: data(calendar, [.calendarColor: "red"]))
        #expect(recolored["options_domain"] == "calendar")
        #expect(recolored["options"] == ["color": "red"])
        #expect(Editor.changes(calendar, data: data(calendar, [.calendarColor: nil]))["options"] == .object(["color": .null]))
        #expect(Editor.changes(calendar, data: Editor.data(of: calendar))["options"] == nil)

        let tracker = Fixtures.input(
            ["entity_id": "device_tracker.phone", "options": ["device_tracker": ["other": 1]]],
            attributes: ["source_type": "router"]
        )
        let moved = Editor.changes(tracker, data: data(tracker, [.associatedZone: "zone.work"]))
        #expect(moved["options_domain"] == "device_tracker")
        // Sent on its own, not among the options the entry had.
        #expect(moved["options"] == ["associated_zone": "zone.work"])
        #expect(Editor.changes(tracker, data: Editor.data(of: tracker))["options"] == nil)
        // Emptied, it is home again: nothing changed.
        #expect(Editor.changes(tracker, data: data(tracker, [.associatedZone: nil]))["options"] == nil)
    }

    // MARK: - Main entity and area

    @Test func aMainEntityHasNoNameAndIsWhereItsDeviceIs() {
        let input = Fixtures.outsideTemperatureInput
        let initial = Editor.data(of: input)
        #expect(Editor.isMainEntity(input))
        #expect(Editor.name(input, data: initial) == nil)
        #expect(!Editor.hasOwnName(input, data: initial))
        #expect(Editor.usesDeviceArea(input, data: initial))
        #expect(Editor.areaId(input, data: initial) == nil)
        #expect(Editor.areaLostBySaving(input, data: initial) == nil)

        // Given a name of its own, it can have an area of its own.
        let named = data(input, [.mainEntity: false, .name: "Thermometer", .useDeviceArea: false, .areaId: "garden"])
        #expect(Editor.name(input, data: named) == "Thermometer")
        #expect(Editor.hasOwnName(input, data: named))
        #expect(!Editor.usesDeviceArea(input, data: named))
        #expect(Editor.changes(input, data: named)["name"] == "Thermometer")
        #expect(Editor.changes(input, data: named)["area_id"] == "garden")
        // No longer the main entity but left without a name, it is still where its device is.
        let nameless = data(input, [.mainEntity: false, .useDeviceArea: false, .areaId: "garden"])
        #expect(Editor.usesDeviceArea(input, data: nameless))
        #expect(Editor.changes(input, data: nameless)["area_id"] == .null)
        #expect(Editor.areaLostBySaving(input, data: nameless) == "garden")
    }

    @Test func anEntityMadeTheMainEntityLosesItsNameAndItsArea() {
        let input = Fixtures.input(Fixtures.outsideTemperatureBattery, deviceName: "Outside Temperature")
        let initial = Editor.data(of: input)
        #expect(initial == [
            "main_entity": false, "name": "Battery", "precision": "default", "entity_id": "outside_temperature_battery",
            "area_id": "garden", "labels": ["battery_powered"], "enabled": true, "visible": true,
            "use_device_area": false, "use_device_area_forced": true,
        ])
        #expect(Editor.changes(input, data: initial)["name"] == .null)
        #expect(Editor.changes(input, data: initial)["area_id"] == "garden")
        #expect(Editor.areaLostBySaving(input, data: initial) == nil)

        // `_computeName`: an empty name says the entity has none, where its integration gives it one.
        let main = data(input, [.mainEntity: true])
        #expect(Editor.changes(input, data: main)["name"] == "")
        #expect(Editor.changes(input, data: main)["area_id"] == .null)
        // What the frontend asks about before saving: "This entity is in Garden…".
        #expect(Editor.areaLostBySaving(input, data: main) == "garden")

        // The device-area switch on: the area is given up, and there is nothing to ask.
        let deviceArea = data(input, [.useDeviceArea: true])
        #expect(Editor.changes(input, data: deviceArea)["area_id"] == .null)
        #expect(Editor.areaLostBySaving(input, data: deviceArea) == nil)
    }

    @Test func aMainEntityThatWasNamedOnceKeepsItsEmptyName() {
        // `name: ""` with a name from its integration: the main entity, by the user's choice.
        let input = Fixtures.input(
            Fixtures.outsideTemperatureBattery.merging(["name": "", "area_id": .null]),
            deviceName: "Outside Temperature"
        )
        #expect(Editor.isMainEntity(input))
        #expect(Editor.data(of: input)["name"] == "Battery")
        #expect(Editor.changes(input, data: Editor.data(of: input))["name"] == "")
        // Made an entity of its own again, it has its integration's name back.
        let own = data(input, [.mainEntity: false])
        #expect(Editor.changes(input, data: own)["name"] == .null)
        #expect(Editor.hasOwnName(input, data: own))
    }

    @Test func aMainEntityWithAnAreaOfItsOwnKeepsItWhileItStaysTheMainEntity() {
        // `_mainEntityWithOwnArea`.
        let input = Fixtures.input(
            Fixtures.outsideTemperature.merging(["area_id": "garden"]),
            deviceName: "Outside Temperature"
        )
        let initial = Editor.data(of: input)
        #expect(!Editor.usesDeviceArea(input, data: initial))
        #expect(Editor.changes(input, data: initial)["area_id"] == "garden")
        #expect(Editor.usesDeviceArea(input, data: data(input, [.mainEntity: false])))
    }

    @Test func theAreaFieldsShowAsTheFrontendShowsThem() {
        let inputs = [
            Fixtures.outsideTemperatureInput,
            Fixtures.input(Fixtures.outsideTemperatureBattery, deviceName: "Outside Temperature"),
            Fixtures.input(Fixtures.outsideTemperature.merging(["area_id": "garden"]), deviceName: "Outside Temperature"),
            Fixtures.input(Fixtures.sunSolarRising, deviceName: "Sun"),
            // An entity of a device the registry does not know.
            Fixtures.input(Fixtures.outsideTemperature),
        ]
        let edits: [[RegistriesEntityField: HADashboardValue?]] = [
            [:], [.mainEntity: true], [.mainEntity: false], [.mainEntity: false, .name: "Own"],
            [.mainEntity: false, .name: nil], [.useDeviceArea: false], [.useDeviceArea: true],
            [.mainEntity: false, .name: "Own", .useDeviceArea: false],
        ]
        for input in inputs {
            let forcedField = field(.useDeviceAreaForced, of: input)
            let switchField = field(.useDeviceArea, of: input)
            let areaField = field(.areaId, of: input)
            #expect(forcedField?.isDisabled == true)
            for edit in edits {
                var edited = data(input, edit)
                if !input.hasDevice {
                    edited["main_entity"] = nil
                }
                let forced = Editor.usesDeviceArea(input, data: edited)
                #expect(HADashboardFormVisibility.isVisible(forcedField?.visible, data: edited) == forced)
                #expect(HADashboardFormVisibility.isVisible(switchField?.visible, data: edited) == !forced)
                // `!this._useDeviceArea && (this._areaId || this._noDeviceArea)`.
                #expect(
                    HADashboardFormVisibility.isVisible(areaField?.visible, data: edited)
                        == (!forced && edited["use_device_area"] == false)
                )
            }
        }
        // The name is not asked of a main entity.
        let input = Fixtures.outsideTemperatureInput
        let nameField = field(.name, of: input)
        #expect(!HADashboardFormVisibility.isVisible(nameField?.visible, data: Editor.data(of: input)))
        #expect(HADashboardFormVisibility.isVisible(nameField?.visible, data: data(input, [.mainEntity: false])))
        let alone = Fixtures.input(Fixtures.gridPower)
        #expect(HADashboardFormVisibility.isVisible(field(.name, of: alone)?.visible, data: Editor.data(of: alone)))
    }

    // MARK: - Restoring and deleting

    @Test func theEntityIdIsRestoredFromWhatTheServerWouldGiveIt() {
        let input = Fixtures.outsideTemperatureInput
        // What the demo server answers `config/entity_registry/get_automatic_entity_ids`.
        let answer: HADashboardValue = ["sensor.outside_temperature": "sensor.garden_outside_temperature"]
        #expect(Editor.automaticObjectId(input, answer: answer) == "garden_outside_temperature")
        #expect(Editor.automaticObjectId(input, answer: ["sensor.outside_temperature": .null]) == nil)
        #expect(Editor.automaticObjectId(input, answer: [:]) == nil)
        #expect(RegistriesServerRequest.automaticEntityIds(entityIds: ["sensor.outside_temperature"]).data == [
            "entity_ids": ["sensor.outside_temperature"],
        ])
    }

    @Test func onlyAnEntityLeftBehindOrAHelperCanBeDeleted() {
        // `.disabled=${!this._helperConfigEntry && !stateObj?.attributes.restored}`.
        #expect(!Editor.canDelete(Fixtures.outsideTemperatureInput))
        #expect(!Editor.canDelete(Fixtures.input(Fixtures.gridPower, state: nil)))
        let restored = Fixtures.input(Fixtures.gridPower, state: "unavailable", attributes: ["restored": true])
        #expect(Editor.canDelete(restored))
        #expect(Editor.deleteRequest(restored) == .removeEntity(entityId: "sensor.grid_power"))
        #expect(Editor.deleteRequest(restored).data == ["entity_id": "sensor.grid_power"])
        #expect(Editor.deleteRequest(restored).command == "config/entity_registry/remove")

        var helper = Fixtures.input(Fixtures.gridPower)
        helper.helperEntry = ConfigEntry(entryId: "01HELPER", domain: "template", title: "Grid power")
        #expect(Editor.canDelete(helper))
        // A helper goes with its entry (`deleteConfigEntry`).
        #expect(Editor.deleteRequest(helper) == .deleteConfigEntry(entryId: "01HELPER"))
    }

    @Test func theDeleteQuestionSaysWhatTheEntityIsPartOf() {
        let strings = RegistriesEntityStrings()
        let english = Locale(identifier: "en_US")
        let main = "Deleting \"Blinds\" is an irreversible action. Are you sure you want to continue?"
        #expect(Editor.deleteText(name: "Blinds", related: nil, strings: strings, locale: english) == main)
        // What the demo server answers `search/related` for a cover: nothing the question counts.
        let unrelated: HADashboardValue = [
            "area": ["living_room"], "floor": ["ground_floor"], "device": ["d789423a6f73b06c11890ca722a40e60"],
            "config_entry": ["01MAACR8TGX9DCWWS8KM66PFCS"], "integration": ["demo"],
        ]
        #expect(Editor.deleteText(name: "Blinds", related: unrelated, strings: strings, locale: english) == main)
        let related: HADashboardValue = [
            "scene": ["scene.movie_night"], "automation": ["automation.a", "automation.b"], "script": ["script.c"],
        ]
        #expect(
            Editor.deleteText(name: "Blinds", related: related, strings: strings, locale: english)
                == main + "\n\nThis entity is part of 2 automations, 1 script, and 1 scene. If you delete it, you "
                + "will need to update those manually."
        )
        #expect(strings.confirmDeleteCount(.group, 1) == "1 group")
        #expect(strings.confirmDeleteCount(.group, 3) == "3 groups")
    }

    // MARK: - Labels alone

    @Test func theLabelsPageSavesOnlyTheLabels() {
        let entry = Fixtures.entry(Fixtures.gridPower)
        #expect(Editor.labelsFields.map(\.name) == ["labels"])
        #expect(Editor.labelsData(of: entry) == ["labels": ["energy"]])
        let request = Editor.labelsRequest(entityId: entry.entityId, data: ["labels": ["energy", "critical"]])
        #expect(request.command == "config/entity_registry/update")
        #expect(request.data == ["entity_id": "sensor.grid_power", "labels": ["energy", "critical"]])
        #expect(Editor.labelsRequest(entityId: entry.entityId, data: [:]).data == [
            "entity_id": "sensor.grid_power", "labels": [],
        ])
    }
}
