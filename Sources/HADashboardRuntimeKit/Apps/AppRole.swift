import Foundation

/// What an app may ask of the Supervisor (`AddonRole`).
public enum AppRole: String, CaseIterable, Sendable {
    case `default`
    case homeassistant
    case backup
    case manager
    case admin
    case unknown

    public init(_ text: String?) {
        self = text.flatMap(AppRole.init(rawValue:)) ?? .unknown
    }
}
