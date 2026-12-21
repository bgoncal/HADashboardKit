import Foundation

/// A device of the device registry in full, as the devices page reads it (`DeviceRegistryEntry`
/// of `config/device_registry/list`).
public struct ConfigDevice: Identifiable, Equatable, Sendable {
    public let id: String
    public let name: String?
    public let nameByUser: String?
    public let manufacturer: String?
    public let model: String?
    public let modelId: String?
    public let swVersion: String?
    public let hwVersion: String?
    public let serialNumber: String?
    public let areaId: String?
    /// The device it talks to Home Assistant through: a hub, a bridge.
    public let viaDeviceId: String?
    /// The device it is a logical part of.
    public let parentDeviceId: String?
    /// The integrations' entries that provide it, the main one first when it has one.
    public let configEntries: [String]
    public let primaryConfigEntry: String?
    /// A service rather than a device in a place (`entry_type: service`).
    public let isService: Bool
    public let disabledBy: RegistryDisabler?
    public let labels: [String]
    public let configurationURL: String?
    /// The ways it is reached, as pairs of a kind (`mac`, `zigbee`) and an address.
    public let connections: [[String]]

    public init(
        id: String,
        name: String? = nil,
        nameByUser: String? = nil,
        manufacturer: String? = nil,
        model: String? = nil,
        modelId: String? = nil,
        swVersion: String? = nil,
        hwVersion: String? = nil,
        serialNumber: String? = nil,
        areaId: String? = nil,
        viaDeviceId: String? = nil,
        parentDeviceId: String? = nil,
        configEntries: [String] = [],
        primaryConfigEntry: String? = nil,
        isService: Bool = false,
        disabledBy: RegistryDisabler? = nil,
        labels: [String] = [],
        configurationURL: String? = nil,
        connections: [[String]] = []
    ) {
        self.id = id
        self.name = name
        self.nameByUser = nameByUser
        self.manufacturer = manufacturer
        self.model = model
        self.modelId = modelId
        self.swVersion = swVersion
        self.hwVersion = hwVersion
        self.serialNumber = serialNumber
        self.areaId = areaId
        self.viaDeviceId = viaDeviceId
        self.parentDeviceId = parentDeviceId
        self.configEntries = configEntries
        self.primaryConfigEntry = primaryConfigEntry
        self.isService = isService
        self.disabledBy = disabledBy
        self.labels = labels
        self.configurationURL = configurationURL
        self.connections = connections
    }

    public init?(value: HADashboardValue) {
        guard let id = value["id"]?.stringValue else {
            return nil
        }
        self.init(
            id: id,
            name: value["name"]?.stringValue,
            nameByUser: value["name_by_user"]?.stringValue,
            manufacturer: value["manufacturer"]?.stringValue,
            model: value["model"]?.stringValue,
            modelId: value["model_id"]?.stringValue,
            swVersion: value["sw_version"]?.stringValue,
            hwVersion: value["hw_version"]?.stringValue,
            serialNumber: value["serial_number"]?.stringValue,
            areaId: value["area_id"]?.stringValue,
            viaDeviceId: value["via_device_id"]?.stringValue,
            parentDeviceId: value["parent_device_id"]?.stringValue,
            configEntries: value["config_entries"]?.stringArrayValue ?? [],
            primaryConfigEntry: value["primary_config_entry"]?.stringValue,
            isService: value["entry_type"]?.stringValue == "service",
            disabledBy: RegistryDisabler(value: value["disabled_by"]),
            labels: value["labels"]?.stringArrayValue ?? [],
            configurationURL: value["configuration_url"]?.stringValue,
            connections: (value["connections"]?.arrayValue ?? []).compactMap(\.stringArrayValue)
        )
    }

    /// Reads the reply to `config/device_registry/list`.
    public static func list(from value: HADashboardValue) -> [ConfigDevice] {
        (value.arrayValue ?? []).compactMap(ConfigDevice.init(value:))
    }

    /// The name the user gave it, else its own (`computeDeviceName`). `nil` when it has neither.
    public var displayName: String? {
        let name = (nameByUser?.isEmpty == false ? nameByUser : name)?.trimmingCharacters(in: .whitespaces)
        return name?.isEmpty == false ? name : nil
    }

    /// Its model as the device page writes it: the model, else its id.
    public var modelName: String? {
        model?.isEmpty == false ? model : modelId
    }

    /// Its entries, the main one first (`sortConfigEntries`).
    public var orderedConfigEntries: [String] {
        guard let primaryConfigEntry, configEntries.contains(primaryConfigEntry) else {
            return configEntries
        }
        return [primaryConfigEntry] + configEntries.filter { $0 != primaryConfigEntry }
    }
}
