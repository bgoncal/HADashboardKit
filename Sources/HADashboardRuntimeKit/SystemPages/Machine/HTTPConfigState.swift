import Foundation

/// The HTTP server's configurations (`HttpConfigState` of `http/config`): the one that is kept,
/// the one on trial after a change, when the trial ends, which one runs, and the built-in one.
///
/// A change restarts Home Assistant on the new configuration as a trial: unless it is confirmed
/// (`http/config/promote`) before ``revertAt``, the server goes back to the kept one.
public struct HTTPConfigState: Equatable, Sendable {
    /// The kept configuration, with its metadata (`created_at`, `error`, `error_message`).
    public var stable: [String: HADashboardValue]
    /// The configuration on trial, or the one that was rolled back (it then carries an `error`).
    public var pending: [String: HADashboardValue]?
    public var revertAt: Date?
    /// `nil` on a server that does not say.
    public var activeConfigType: HTTPActiveConfigType?
    /// The built-in configuration, on a server that says it.
    public var defaultConfig: [String: HADashboardValue]?

    public init(
        stable: [String: HADashboardValue],
        pending: [String: HADashboardValue]? = nil,
        revertAt: Date? = nil,
        activeConfigType: HTTPActiveConfigType? = nil,
        defaultConfig: [String: HADashboardValue]? = nil
    ) {
        self.stable = stable
        self.pending = pending
        self.revertAt = revertAt
        self.activeConfigType = activeConfigType
        self.defaultConfig = defaultConfig
    }

    /// The state of an `http/config` answer; `nil` without a kept configuration.
    public init?(value: HADashboardValue) {
        guard let stable = value["stable"]?.objectValue else {
            return nil
        }
        self.init(
            stable: stable,
            pending: value["pending"]?.objectValue,
            revertAt: ServerDate.date(value["revert_at"]),
            activeConfigType: value.machineWord("active_config_type", unknown: HTTPActiveConfigType.unknown),
            defaultConfig: value["default"]?.objectValue
        )
    }

    /// The error a rolled back configuration carries, when it has one.
    private var pendingError: String? {
        pending?["error"]?.stringValue.flatMap { $0.isEmpty ? nil : $0 }
    }

    /// Whether a configuration is on trial and waits to be confirmed or reverted: what the
    /// frontend asks about over everything, as soon as it connects, to administrators.
    public var needsConfirmation: Bool {
        pending != nil && pendingError == nil
    }

    /// The configuration that was rolled back and is kept to be shown, when there is one.
    public var revertedPending: [String: HADashboardValue]? {
        pendingError == nil ? nil : pending
    }

    /// Whether the rolled back configuration was simply not confirmed in time
    /// (`error == "not_promoted"`).
    public var wasNotConfirmed: Bool {
        pendingError == "not_promoted"
    }

    /// Why the rolled back configuration could not be applied: its message, else its code.
    public var revertReason: String {
        pending?["error_message"]?.stringValue ?? pendingError ?? ""
    }

    /// The settings the configuration on trial changes, in the frontend's order.
    public var changedFields: [HTTPConfigField] {
        guard let pending else {
            return []
        }
        return HTTPConfigField.allCases.filter { stable[$0.rawValue] != pending[$0.rawValue] }
    }
}
