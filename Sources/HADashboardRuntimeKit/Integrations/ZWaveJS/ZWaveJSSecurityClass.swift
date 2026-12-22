import Foundation

/// A security class of a device (`SecurityClass`).
public enum ZWaveJSSecurityClass: Int, CaseIterable, Sendable {
    /// Used by the driver during inclusion.
    case temporary = -2
    /// Included without security.
    case none = -1
    case s2Unauthenticated = 0
    case s2Authenticated = 1
    case s2AccessControl = 2
    case s0Legacy = 7
    /// A value this version does not know.
    case unknown = -100

    /// The case a number the server sent stands for; ``unknown`` for one that stands for none.
    public init(number: Int?) {
        self = number.flatMap(Self.init(rawValue:)) ?? .unknown
    }

    /// The case a value the server sent stands for.
    public init(value: HADashboardValue?) {
        self.init(number: value?.intValue)
    }

    /// The name the frontend's translations know the class by (`SecurityClass[value]`).
    public var name: String {
        switch self {
        case .temporary: "Temporary"
        case .none: "None"
        case .s2Unauthenticated: "S2_Unauthenticated"
        case .s2Authenticated: "S2_Authenticated"
        case .s2AccessControl: "S2_AccessControl"
        case .s0Legacy: "S0_Legacy"
        case .unknown: "Unknown"
        }
    }
}
