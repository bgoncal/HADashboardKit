import Foundation

/// What a dashboard resource is (`LovelaceResource["type"]`).
public enum DashboardResourceType: String, CaseIterable, Sendable {
    case module
    case css
    /// Deprecated: only offered for a resource that already is one.
    case js
    /// Deprecated: only offered for a resource that already is one.
    case html
    case unknown

    public init(serverValue: String?) {
        self = serverValue.flatMap(Self.init(rawValue:)) ?? .unknown
    }

    /// The type an address suggests by its ending (`detectResourceType`): a stylesheet or a
    /// JavaScript module.
    public static func detected(fromURL url: String) -> DashboardResourceType? {
        let ending = url.split(separator: ".", omittingEmptySubsequences: false).last.map(String.init) ?? ""
        switch ending {
        case "css": return .css
        case "js": return .module
        default: return nil
        }
    }

    /// The types the dialog offers for a resource: the two that are current, and the resource's
    /// own when it is a deprecated one.
    public static func offered(for current: DashboardResourceType?) -> [DashboardResourceType] {
        var types: [DashboardResourceType] = [.module, .css]
        if current == .js || current == .html, let current {
            types.append(current)
        }
        return types
    }
}
