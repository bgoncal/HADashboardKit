import Foundation

/// Points a duplicated dashboard's own links at the copy (`replace-dashboard-links.ts`): the
/// navigation of its cards, its area cards, its web links and frames, and what it casts.
public enum DashboardLinkReplacer {
    /// Points a root-relative path at another dashboard. Only the first part is replaced, so a
    /// view that shares its path with the dashboard keeps it.
    public static func replaceDashboard(inPath path: String, from: String, to: String) -> String {
        guard path.hasPrefix("/" + from) else {
            return path
        }
        let rest = path.dropFirst(from.count + 1)
        guard let first = rest.first else {
            return "/" + to
        }
        return "/?#".contains(first) ? "/" + to + rest : path
    }

    /// A dashboard's configuration with its links to itself pointed at another address. A
    /// dashboard that is generated has no links of its own and is handed back.
    public static func replaceLinks(in config: HADashboardValue, from: String, to: String) -> HADashboardValue {
        guard config["strategy"] == nil else {
            return config
        }
        return replace(config, from: from, to: to)
    }

    private static func replace(_ value: HADashboardValue, from: String, to: String) -> HADashboardValue {
        switch value {
        case let .array(items):
            return .array(items.map { replace($0, from: from, to: to) })
        case let .object(object):
            // A strategy's options are not a card's configuration.
            var result = object.reduce(into: [String: HADashboardValue]()) { result, entry in
                result[entry.key] = entry.key == "strategy" ? entry.value : replace(entry.value, from: from, to: to)
            }
            if let key = linkKey(of: object), let link = result[key]?.stringValue {
                result[key] = .string(replaceDashboard(inPath: link, from: from, to: to))
            }
            if object["type"]?.stringValue == "cast", object["dashboard"]?.stringValue == from {
                result["dashboard"] = .string(to)
            }
            return .object(result)
        default:
            return value
        }
    }

    /// The field of a card or an action that holds a link, when it has one.
    private static func linkKey(of object: [String: HADashboardValue]) -> String? {
        switch object["action"]?.stringValue {
        case "navigate": return "navigation_path"
        case "url": return "url_path"
        default: break
        }
        switch object["type"]?.stringValue {
        case "area": return "navigation_path"
        case "weblink", "iframe": return "url"
        default: return nil
        }
    }
}
