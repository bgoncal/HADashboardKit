import Foundation

/// What the Supervisor's app manager is doing to an app that the list of installed apps says
/// (`_operations` in `ha-config-apps-installed.ts`): any other job (`update`, `rebuild`, `restore`)
/// reads as ``unknown`` and is not shown.
public enum AppOperation: String, CaseIterable, Sendable {
    case install
    case uninstall
    case unknown

    public init(_ text: String?) {
        self = text.flatMap(AppOperation.init(rawValue:)) ?? .unknown
    }
}
