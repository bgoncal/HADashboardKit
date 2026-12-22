import Foundation

/// A configuration parameter of a Z-Wave device (`ZWaveJSNodeConfigParam`), with the rules the
/// node configuration page draws and checks it by.
public struct ZWaveJSConfigParameter: Equatable, Identifiable, Sendable {
    /// A named value of a parameter (`metadata.states`).
    public struct State: Equatable, Sendable {
        public var value: Int
        public var label: String

        public init(value: Int, label: String) {
            self.value = value
            self.label = label
        }
    }

    /// How the page lets a parameter be changed.
    public enum Control: Equatable, Sendable {
        /// A switch: a boolean, or two states named disabled and enabled.
        case toggle
        /// A number typed in, with named values to pick from when the range is small.
        case manualEntry(states: [State])
        /// One of a few named values (fewer than five), in a menu.
        case select(states: [State])
        /// One of many named values, in a picker.
        case picker(states: [State])
        /// A value that is only shown.
        case text
    }

    /// What became of a number typed for a parameter.
    public enum Entry: Equatable, Sendable {
        /// The value the parameter already has: nothing to do.
        case unchanged
        case value(Int)
        /// `error_not_numeric`
        case notNumeric
        /// `error_not_in_range`
        case notInRange(min: Int?, max: Int?)
    }

    /// The parameter's key in the server's answer, which its updates name too.
    public var id: String
    public var property: Int
    /// The bitmask of a partial parameter.
    public var propertyKey: Int?
    /// `nil` for the root endpoint.
    public var endpoint: Int?
    public var value: Int?
    /// `enumerated`, `manual_entry`, `boolean`, `range`, `undefined`.
    public var valueType: String
    public var label: String?
    public var description: String?
    public var min: Int?
    public var max: Int?
    public var isWriteable: Bool
    public var unit: String?
    /// The named values, by ascending value, as the frontend lists an object's numeric keys.
    public var states: [State]
    public var defaultValue: Int?

    public init(
        id: String,
        property: Int,
        propertyKey: Int? = nil,
        endpoint: Int? = nil,
        value: Int? = nil,
        valueType: String,
        label: String? = nil,
        description: String? = nil,
        min: Int? = nil,
        max: Int? = nil,
        isWriteable: Bool = true,
        unit: String? = nil,
        states: [State] = [],
        defaultValue: Int? = nil
    ) {
        self.id = id
        self.property = property
        self.propertyKey = propertyKey
        self.endpoint = endpoint
        self.value = value
        self.valueType = valueType
        self.label = label
        self.description = description
        self.min = min
        self.max = max
        self.isWriteable = isWriteable
        self.unit = unit
        self.states = states
        self.defaultValue = defaultValue
    }

    public init?(id: String, value: HADashboardValue) {
        guard let property = value["property"]?.intValue else {
            return nil
        }
        let metadata = value["metadata"]
        let states = (metadata?["states"]?.objectValue ?? [:])
            .compactMap { key, label in Int(key).map { State(value: $0, label: label.stringValue ?? "") } }
            .sorted { $0.value < $1.value }
        self.init(
            id: id,
            property: property,
            propertyKey: value["property_key"]?.intValue,
            endpoint: value["endpoint"]?.intValue,
            value: value["value"]?.intValue,
            valueType: value["configuration_value_type"]?.stringValue ?? "",
            label: metadata?["label"]?.stringValue,
            description: metadata?["description"]?.stringValue,
            min: metadata?["min"]?.intValue,
            max: metadata?["max"]?.intValue,
            isWriteable: metadata?["writeable"]?.boolValue == true,
            unit: metadata?["unit"]?.stringValue,
            states: states,
            defaultValue: metadata?["default"]?.intValue
        )
    }

    /// The parameters of a `zwave_js/get_config_parameters` answer, grouped by endpoint (the
    /// root as 0) in ascending order, each group sorted by parameter number, then bitmask.
    public static func byEndpoint(from value: HADashboardValue)
        -> [(endpoint: Int, parameters: [ZWaveJSConfigParameter])] {
        let all = (value.objectValue ?? [:]).compactMap { ZWaveJSConfigParameter(id: $0.key, value: $0.value) }
        return Dictionary(grouping: all) { $0.endpoint ?? 0 }
            .sorted { $0.key < $1.key }
            .map { endpoint, parameters in
                (endpoint, parameters.sorted {
                    $0.property != $1.property
                        ? $0.property < $1.property
                        : ($0.propertyKey ?? 0) < ($1.propertyKey ?? 0)
                })
            }
    }

    /// The bitmask as the page writes it: hexadecimal, without a prefix.
    public var bitmaskText: String? {
        propertyKey.map { String($0, radix: 16) }
    }

    /// Whether two states, 0 named "disable(d)" and 1 named "enable(d)", make the parameter a
    /// switch (`_isEnumeratedBool`).
    public var isEnumeratedBoolean: Bool {
        guard valueType == "enumerated", states.count == 2, states[0].value == 0, states[1].value == 1 else {
            return false
        }
        return ["disable", "disabled"].contains(states[0].label.lowercased())
            && ["enable", "enabled"].contains(states[1].label.lowercased())
    }

    public var isBoolean: Bool {
        valueType == "boolean" || isEnumeratedBoolean
    }

    public var control: Control {
        if isBoolean {
            return .toggle
        }
        switch valueType {
        case "manual_entry":
            // Named values are offered when the range is at most a hundred wide.
            if !states.isEmpty, let min, let max, max - min <= 100 {
                return .manualEntry(states: states)
            }
            return .manualEntry(states: [])
        case "enumerated":
            return states.count < 5 ? .select(states: states) : .picker(states: states)
        default:
            return .text
        }
    }

    /// The name of a value, when it has one.
    public func label(of value: Int) -> String? {
        states.first { $0.value == value }?.label
    }

    /// What is written after "Default:" for a parameter that can be written and has a default:
    /// yes or no for a switch, the default's name (with its number, for a typed one), or the
    /// number.
    public func defaultText(yes: String, no: String) -> String? {
        guard isWriteable, let defaultValue else {
            return nil
        }
        if isBoolean {
            return defaultValue == 1 ? yes : no
        }
        if let name = label(of: defaultValue), !name.isEmpty {
            return valueType == "manual_entry" ? "\(defaultValue) - \(name)" : name
        }
        return String(defaultValue)
    }

    /// What a number typed for the parameter comes to (`_numericInputChanged`): nothing typed or
    /// not a number is an error, as is one outside the parameter's range.
    public func entry(_ text: String) -> Entry {
        let trimmed = text.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty, let number = Double(trimmed), number.rounded() == number, abs(number) < 1e15 else {
            return .notNumeric
        }
        let typed = Int(number)
        if typed == value {
            return .unchanged
        }
        if let min, typed < min {
            return .notInRange(min: min, max: max)
        }
        if let max, typed > max {
            return .notInRange(min: min, max: max)
        }
        return .value(typed)
    }

    /// The request that sets the parameter to a value, as `_updateConfigParameter` sends it: the
    /// root endpoint as 0, and the bitmask only when it is not zero.
    public func setRequest(deviceId: String, value: Int) -> ZWaveJSServerRequest {
        .setConfigParameter(
            deviceId: deviceId,
            property: property,
            endpoint: endpoint ?? 0,
            value: value,
            propertyKey: propertyKey.flatMap { $0 == 0 ? nil : $0 }
        )
    }

    /// Whether a node's command classes let every parameter be reset at once: the Configuration
    /// command class (0x70) at version 4 or above, on any endpoint.
    public static func canResetAll(capabilities: [Int: [ZWaveJSEndpointCapability]]) -> Bool {
        capabilities.values.contains { $0.contains { $0.id == 0x70 && $0.version >= 4 } }
    }

    /// The request that resets every parameter of a device to its default (`resetAll` of the
    /// Configuration command class).
    public static func resetAllRequest(deviceId: String) -> ZWaveJSServerRequest {
        .invokeCCApi(
            deviceId: deviceId,
            commandClass: 0x70,
            endpoint: nil,
            methodName: "resetAll",
            parameters: [],
            waitForResult: true
        )
    }
}
