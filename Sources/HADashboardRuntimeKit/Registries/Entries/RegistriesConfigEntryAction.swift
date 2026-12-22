import Foundation

/// What the menu of an integration's entry does (`ha-config-entry-row`), in the menu's order.
public enum RegistriesConfigEntryAction: String, CaseIterable, Sendable {
    case reload
    case rename
    /// Copies the entry's id.
    case copy
    case diagnostics
    case reconfigure
    case systemOptions = "system_options"
    case enable
    case disable
    case delete

    /// The actions the frontend puts under the menu's divider.
    public var isBelowDivider: Bool {
        ![.reload, .rename, .copy].contains(self)
    }

    /// Whether the menu draws the action as one that takes something away.
    public var isDestructive: Bool {
        self == .disable || self == .delete
    }

    /// The actions an entry's menu offers, as the frontend decides them.
    ///
    /// - Parameter hasDiagnostics: Whether the entry's integration hands out diagnostics for an
    ///   entry (`diagnostics/list`).
    public static func actions(
        for details: RegistriesConfigEntryDetails,
        hasDiagnostics: Bool
    ) -> [RegistriesConfigEntryAction] {
        let isDisabled = details.disabledBy != nil
        return allCases.filter { action in
            switch action {
            case .reload:
                !isDisabled && details.isRecoverable && details.supportsUnload && !details.isSystem
            case .rename, .copy, .systemOptions:
                true
            case .diagnostics:
                hasDiagnostics && details.entry.state == .loaded
            case .reconfigure:
                !isDisabled && details.supportsReconfigure && !details.isSystem
            case .enable:
                details.disabledBy == .user
            case .disable:
                details.disabledBy != .user && !details.isSystem
            case .delete:
                !details.isSystem
            }
        }
    }
}
