import Foundation

/// Whether an app starts with the system (`boot` in `HassioAddonDetails`).
public enum AppBoot: String, CaseIterable, Sendable {
    case auto
    case manual
    case unknown

    public init(_ text: String?) {
        self = text.flatMap(AppBoot.init(rawValue:)) ?? .unknown
    }
}
