import Foundation

/// The Zigbee integration's configuration (`ZHAConfiguration`): what each section holds, and the
/// forms of the sections, as `zha/configuration` answers. The options page edits the
/// `zha_options` section and saves every section back at once.
public struct ZHAConfiguration: Equatable, Sendable {
    /// What each section holds, by section then by option.
    public var data: [String: [String: HADashboardValue]]
    /// The form of each section, as the server sends it (`HaFormSchema[]`).
    public var schemas: [String: [HADashboardValue]]

    /// The section the options page edits.
    public static let optionsSection = "zha_options"

    /// The timeouts the options page offers by name, in seconds (`PREDEFINED_TIMEOUTS`).
    public static let predefinedTimeouts = [1800, 3600, 7200, 21600, 43200, 86400]
    /// After how long a mains-powered device is unavailable unless set otherwise.
    public static let defaultMainsTimeout = 7200
    /// After how long a battery-powered device is unavailable unless set otherwise.
    public static let defaultBatteryTimeout = 21600

    public init(data: [String: [String: HADashboardValue]] = [:], schemas: [String: [HADashboardValue]] = [:]) {
        self.data = data
        self.schemas = schemas
    }

    public init(value: HADashboardValue) {
        self.init(
            data: (value["data"]?.objectValue ?? [:]).mapValues { $0.objectValue ?? [:] },
            schemas: (value["schemas"]?.objectValue ?? [:]).mapValues { $0.arrayValue ?? [] }
        )
    }

    /// The sections the dashboard lists besides the options, in the server's words, sorted so the
    /// list is always the same.
    public var otherSections: [String] {
        schemas.keys.filter { $0 != Self.optionsSection }.sorted()
    }

    /// What is sent back to save: every section's data.
    public var dataValue: HADashboardValue {
        .object(data.mapValues { .object($0) })
    }

    public func bool(_ option: ZHAOption) -> Bool {
        data[Self.optionsSection]?[option.rawValue]?.boolValue ?? option.defaultBool
    }

    public func number(_ option: ZHAOption) -> Double {
        data[Self.optionsSection]?[option.rawValue]?.doubleValue ?? option.defaultNumber
    }

    public mutating func set(_ option: ZHAOption, to value: HADashboardValue) {
        data[Self.optionsSection, default: [:]][option.rawValue] = value
    }

    /// Whether a timeout is none of the named ones, so the page opens on "Custom" with its field.
    public func isCustomTimeout(_ option: ZHAOption) -> Bool {
        guard let seconds = data[Self.optionsSection]?[option.rawValue]?.doubleValue else {
            return false
        }
        return !Self.predefinedTimeouts.map(Double.init).contains(seconds)
    }
}
