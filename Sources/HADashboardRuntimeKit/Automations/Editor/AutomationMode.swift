import Foundation

/// What an automation or script does when it is started while it runs (`MODES` of
/// `src/data/script.ts`).
public enum AutomationMode: String, CaseIterable, Sendable {
    case single
    case restart
    case queued
    case parallel
    /// A mode this package does not know.
    case unknown

    /// The modes the editor offers, in the frontend's order.
    public static let offered: [AutomationMode] = [.single, .restart, .queued, .parallel]

    /// The mode of a configuration: `single` when it names none.
    public init(_ rawValue: String?) {
        guard let rawValue else {
            self = .single
            return
        }
        self = AutomationMode(rawValue: rawValue) ?? .unknown
    }

    /// Whether the mode counts runs, so has a `max` (`MODES_MAX`).
    public var hasMax: Bool {
        self == .queued || self == .parallel
    }

    /// `AUTOMATION_DEFAULT_MAX`.
    public static let defaultMax = 10
}
