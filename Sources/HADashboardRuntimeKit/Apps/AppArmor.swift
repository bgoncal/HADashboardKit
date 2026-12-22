import Foundation

/// An installed app's AppArmor profile (`AddonAppArmour`).
public enum AppArmor: String, CaseIterable, Sendable {
    case disable
    case `default`
    case profile
    case unknown

    public init(_ text: String?) {
        self = text.flatMap(AppArmor.init(rawValue:)) ?? .unknown
    }
}
