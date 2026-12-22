import Foundation
@testable import HADashboardRuntimeKit

/// Entries of the entity registry as a real server answers `config/entity_registry/get` (Home
/// Assistant 2026.12.3, the demo home), and what goes with them.
enum RegistriesEntityFixtures {
    /// A sensor of a device with no name of its own: the device's main entity.
    static let outsideTemperature: HADashboardValue = [
        "aliases": [.null], "area_id": .null, "capabilities": ["state_class": "measurement"], "categories": [:],
        "config_entry_id": "01MAACR8TGX9DCWWS8KM66PFCS", "config_subentry_id": .null,
        "created_at": 1_797_792_736.320914, "device_class": .null,
        "device_id": "7f9b3db4211c0c08acfe9ad866082455", "disabled_by": .null, "entity_category": .null,
        "entity_id": "sensor.outside_temperature", "hidden_by": .null, "icon": .null,
        "id": "c19a105004b58ad3e60bae07d4afa84d", "labels": [], "modified_at": 1_797_792_736.352512,
        "name": .null, "next_name_part": "device",
        "options": ["conversation": ["should_expose": true], "sensor": ["suggested_display_precision": 1]],
        "original_device_class": "temperature", "original_icon": .null, "original_name": .null,
        "platform": "demo", "translation_key": .null, "unique_id": "sensor_1",
    ]

    /// A sensor with no device, in an area, with a label.
    static let gridPower: HADashboardValue = [
        "aliases": [.null], "area_id": "utility_room", "capabilities": ["state_class": "measurement"],
        "categories": [:], "config_entry_id": .null, "config_subentry_id": .null,
        "created_at": 1_797_792_735.957051, "device_class": .null, "device_id": .null, "disabled_by": .null,
        "entity_category": .null, "entity_id": "sensor.grid_power", "hidden_by": .null, "icon": .null,
        "id": "468017f166d641be7127cb100e9b2f02", "labels": ["energy"], "modified_at": 1_797_793_089.685238,
        "name": .null, "next_name_part": "area",
        "options": ["conversation": ["should_expose": false], "sensor": ["suggested_display_precision": 0]],
        "original_device_class": "power", "original_icon": .null, "original_name": "Grid power",
        "platform": "template", "translation_key": .null, "unique_id": "nh_grid_power",
    ]

    /// A cover of a device, with favourite positions among its options.
    static let livingRoomWindow: HADashboardValue = [
        "aliases": [.null], "area_id": .null,
        "capabilities": ["closed_tilt_positions": [0], "open_tilt_position": 100, "supported_speeds": ["slow", "fast"]],
        "categories": [:], "config_entry_id": "01MAACR8TGX9DCWWS8KM66PFCS", "config_subentry_id": .null,
        "created_at": 1_797_792_736.282537, "device_class": .null,
        "device_id": "d789423a6f73b06c11890ca722a40e60", "disabled_by": .null, "entity_category": .null,
        "entity_id": "cover.living_room_window", "hidden_by": .null, "icon": .null,
        "id": "dcd121490e693d3cb95fed54f450d8dd", "labels": [], "modified_at": 1_797_896_996.903159,
        "name": .null, "next_name_part": "device",
        "options": [
            "conversation": ["should_expose": true],
            "cover": ["favorite_positions": [0, 25, 50, 100], "favorite_tilt_positions": [0, 45, 90]],
        ],
        "original_device_class": "blind", "original_icon": .null, "original_name": .null, "platform": "demo",
        "translation_key": "living_room_window", "unique_id": "cover_3",
    ]

    /// A lock with no device.
    static let openableLock: HADashboardValue = [
        "aliases": [.null], "area_id": "hallway", "capabilities": .null, "categories": [:],
        "config_entry_id": "01MAACR8HQAZWY9NZ5MTNAJ0MN", "config_subentry_id": .null,
        "created_at": 1_797_792_736.157553, "device_class": .null, "device_id": .null, "disabled_by": .null,
        "entity_category": .null, "entity_id": "lock.openable_lock", "hidden_by": .null, "icon": .null,
        "id": "fefe75a4db1af65c78a93f4d18c087d6", "labels": [], "modified_at": 1_797_793_089.668598,
        "name": .null, "next_name_part": "area", "options": ["conversation": ["should_expose": false]],
        "original_device_class": .null, "original_icon": .null, "original_name": "Openable lock",
        "platform": "kitchen_sink", "translation_key": .null, "unique_id": "kitchen_sink_lock_001",
    ]

    /// A diagnostic binary sensor of a device, which its integration disabled.
    static let sunSolarRising: HADashboardValue = [
        "aliases": [.null], "area_id": .null, "capabilities": .null, "categories": [:],
        "config_entry_id": "01MAACR8DCD2CWJAPSTSW3TFH3", "config_subentry_id": .null,
        "created_at": 1_797_792_735.664874, "device_class": .null,
        "device_id": "4e242ff8cc148b5d84278c92d8ff0589", "disabled_by": "integration",
        "entity_category": "diagnostic", "entity_id": "binary_sensor.sun_solar_rising", "hidden_by": .null,
        "icon": .null, "id": "c5324b1d14a99cf757f0756e7b0c6d25", "labels": [],
        "modified_at": 1_797_792_735.664918, "name": .null, "next_name_part": "device", "options": [:],
        "original_device_class": .null, "original_icon": .null, "original_name": "Solar rising",
        "platform": "sun", "translation_key": "solar_rising",
        "unique_id": "01MAACR8DCD2CWJAPSTSW3TFH3-solar_rising",
    ]

    /// An alarm panel with no device, with a label.
    static let securityAlarm: HADashboardValue = [
        "aliases": [.null], "area_id": "hallway", "capabilities": .null, "categories": [:],
        "config_entry_id": "01MAACR8TGX9DCWWS8KM66PFCS", "config_subentry_id": .null,
        "created_at": 1_797_792_736.265833, "device_class": .null, "device_id": .null, "disabled_by": .null,
        "entity_category": .null, "entity_id": "alarm_control_panel.security", "hidden_by": .null,
        "icon": .null, "id": "6198691f32f6d232e1e8d1ca024707dd", "labels": ["security"],
        "modified_at": 1_797_793_089.68422, "name": .null, "next_name_part": "area",
        "options": ["conversation": ["should_expose": false]], "original_device_class": .null,
        "original_icon": .null, "original_name": "Security", "platform": "demo", "translation_key": .null,
        "unique_id": "demo_alarm_control_panel",
    ]

    /// A binary sensor written in YAML: a door.
    static let frontDoor: HADashboardValue = [
        "aliases": [.null], "area_id": "hallway", "capabilities": .null, "categories": [:],
        "config_entry_id": .null, "config_subentry_id": .null, "created_at": 1_797_792_735.97085,
        "device_class": .null, "device_id": .null, "disabled_by": .null, "entity_category": .null,
        "entity_id": "binary_sensor.front_door", "hidden_by": .null, "icon": .null,
        "id": "113d4b45e7e1b73461ad50ad131827ff", "labels": ["security"], "modified_at": 1_797_793_089.684579,
        "name": .null, "next_name_part": "area", "options": ["conversation": ["should_expose": true]],
        "original_device_class": "door", "original_icon": .null, "original_name": "Front door",
        "platform": "template", "translation_key": .null, "unique_id": "nh_front_door",
    ]

    /// A switch of a device.
    static let decorativeLights: HADashboardValue = [
        "aliases": [.null], "area_id": .null, "capabilities": .null, "categories": [:],
        "config_entry_id": "01MAACR8TGX9DCWWS8KM66PFCS", "config_subentry_id": .null,
        "created_at": 1_797_792_736.323142, "device_class": .null,
        "device_id": "ac583fdd4f895be4405dc2a29bf45d4e", "disabled_by": .null, "entity_category": .null,
        "entity_id": "switch.decorative_lights", "hidden_by": .null, "icon": .null,
        "id": "b649dc3bee225eedc78e70267f82b817", "labels": [], "modified_at": 1_797_792_736.352935,
        "name": .null, "next_name_part": "device", "options": ["conversation": ["should_expose": true]],
        "original_device_class": .null, "original_icon": .null, "original_name": .null, "platform": "demo",
        "translation_key": .null, "unique_id": "switch1",
    ]

    /// A diagnostic sensor of a device with a name and an area of its own.
    static let outsideTemperatureBattery: HADashboardValue = [
        "aliases": [.null], "area_id": "garden", "capabilities": ["state_class": "measurement"],
        "categories": [:], "config_entry_id": "01MAACR8TGX9DCWWS8KM66PFCS", "config_subentry_id": .null,
        "created_at": 1_797_792_736.321094, "device_class": .null,
        "device_id": "7f9b3db4211c0c08acfe9ad866082455", "disabled_by": .null,
        "entity_category": "diagnostic", "entity_id": "sensor.outside_temperature_battery",
        "hidden_by": .null, "icon": .null, "id": "1af05cc4a45726017b5fb09484459f5b",
        "labels": ["battery_powered"], "modified_at": 1_797_793_089.683883, "name": .null,
        "next_name_part": "area", "options": ["conversation": ["should_expose": false]],
        "original_device_class": "battery", "original_icon": .null, "original_name": "Battery",
        "platform": "demo", "translation_key": .null, "unique_id": "battery_1",
    ]

    /// What the server lists as exposed (`homeassistant/expose_entity/list`), cut to three entities.
    static let exposedEntities: HADashboardValue = [
        "exposed_entities": [
            "sensor.outside_temperature": ["conversation": true],
            "cover.living_room_window": ["conversation": true],
            "humidifier.humidifier": ["conversation": true],
        ],
    ]

    static func entry(_ value: HADashboardValue) -> RegistriesEntityEntry {
        RegistriesEntityEntry(value: value) ?? RegistriesEntityEntry(entityId: "")
    }

    /// The form's input for an entry, with the state the demo home has for it.
    static func input(
        _ value: HADashboardValue,
        state: String? = "on",
        attributes: [String: HADashboardValue] = [:],
        deviceName: String? = nil,
        convertibleUnits: [String] = []
    ) -> RegistriesEntityEditorInput {
        RegistriesEntityEditorInput(
            entry: entry(value),
            state: state,
            attributes: attributes,
            deviceName: deviceName,
            convertibleUnits: convertibleUnits
        )
    }

    /// The outside temperature as the demo home has it: 15.6 °C, of the device "Outside Temperature".
    static let outsideTemperatureInput = input(
        outsideTemperature,
        state: "15.6",
        attributes: ["state_class": "measurement", "unit_of_measurement": "°C", "device_class": "temperature"],
        deviceName: "Outside Temperature",
        convertibleUnits: ["K", "°C", "°F"]
    )
}
