import Foundation

/// What the server shares with Home Assistant's analytics, as `analytics` answers and
/// `analytics/preferences` takes it. A part the server did not mention is `nil`.
public struct AnalyticsPreferences: Equatable, Sendable {
    /// Basic analytics: the installation, its version and where it is.
    public var base: Bool?
    /// Which integrations are used.
    public var usage: Bool?
    /// How many entities, automations and the like there are.
    public var statistics: Bool?
    /// Crash reports and diagnostics.
    public var diagnostics: Bool?
    /// Anonymous snapshots of devices, to improve how they are supported.
    public var snapshots: Bool?

    public init(
        base: Bool? = nil,
        usage: Bool? = nil,
        statistics: Bool? = nil,
        diagnostics: Bool? = nil,
        snapshots: Bool? = nil
    ) {
        self.base = base
        self.usage = usage
        self.statistics = statistics
        self.diagnostics = diagnostics
        self.snapshots = snapshots
    }

    /// The preferences in an `analytics` answer's `preferences`.
    public init(value: HADashboardValue?) {
        self.init(
            base: value?["base"]?.boolValue,
            usage: value?["usage"]?.boolValue,
            statistics: value?["statistics"]?.boolValue,
            diagnostics: value?["diagnostics"]?.boolValue,
            snapshots: value?["snapshots"]?.boolValue
        )
    }

    /// The preferences as `analytics/preferences` takes them: only what is known.
    public var value: HADashboardValue {
        var object: [String: HADashboardValue] = [:]
        object["base"] = base.map(HADashboardValue.bool)
        object["usage"] = usage.map(HADashboardValue.bool)
        object["statistics"] = statistics.map(HADashboardValue.bool)
        object["diagnostics"] = diagnostics.map(HADashboardValue.bool)
        object["snapshots"] = snapshots.map(HADashboardValue.bool)
        return .object(object)
    }

    /// A part of the analytics, as the page lists them.
    public enum Part: String, CaseIterable, Sendable {
        case base
        case usage
        case statistics
        case diagnostics
    }

    public subscript(part: Part) -> Bool {
        switch part {
        case .base: base ?? false
        case .usage: usage ?? false
        case .statistics: statistics ?? false
        case .diagnostics: diagnostics ?? false
        }
    }

    /// The preferences once a part is switched (`ha-analytics`' `_handleRowClick`): usage and
    /// statistics need basic analytics, so switching one on switches it on, and switching basic
    /// analytics off switches them off.
    public func setting(_ part: Part, to isOn: Bool) -> AnalyticsPreferences {
        var preferences = self
        switch part {
        case .base: preferences.base = isOn
        case .usage: preferences.usage = isOn
        case .statistics: preferences.statistics = isOn
        case .diagnostics: preferences.diagnostics = isOn
        }
        if [.usage, .statistics].contains(part), isOn {
            preferences.base = true
        } else if part == .base, !isOn {
            preferences.usage = false
            preferences.statistics = false
        }
        return preferences
    }

    /// Whether a part can be switched: usage and statistics only with basic analytics on.
    public func canSet(_ part: Part) -> Bool {
        [.usage, .statistics].contains(part) ? base == true : true
    }
}
