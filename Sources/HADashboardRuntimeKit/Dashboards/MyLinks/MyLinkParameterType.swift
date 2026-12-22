import Foundation

/// What a parameter of a My link has to be (`ParamType` of the frontend's `ha-panel-my`), by the
/// word the frontend writes for it.
public enum MyLinkParameterType: String, CaseIterable, Sendable {
    /// Has to be given.
    case string
    /// Left out when it is not given.
    case optionalString = "string?"
    /// Has to be given, as an address the frontend would not have to clean.
    case url
    /// A type this package does not know: a link with such a parameter is refused.
    case unknown

    public init(frontendValue: String) {
        self = Self(rawValue: frontendValue) ?? .unknown
    }

    /// Whether a link may leave the parameter out.
    public var isOptional: Bool {
        self == .optionalString
    }

    /// Whether a value is one the frontend takes (`_checkParamType`).
    public func accepts(_ value: String) -> Bool {
        switch self {
        case .string, .optionalString: true
        case .url: MyLinkURLSanitizer.accepts(value)
        case .unknown: false
        }
    }
}
