import Foundation

/// An address of the frontend (`/config/zwave_js/node_config/abc?config_entry=123`) taken apart:
/// the parts of its path, and its query. What the routes of the integrations' panels are read
/// from and written back to.
public struct IntegrationAddress: Equatable, Sendable {
    /// The parts of the path, without the empty ones: `["config", "zwave_js", "node_config", "abc"]`.
    public var components: [String]
    /// The query's values by name, percent-decoded. A name given twice keeps its last value.
    public var query: [String: String]

    public init(components: [String], query: [String: String] = [:]) {
        self.components = components
        self.query = query
    }

    /// Reads an address: a path, with or without a query, a fragment or the server's own address
    /// before it.
    public init(_ address: String) {
        var path = address
        var query: [String: String] = [:]
        if let fragment = path.firstIndex(of: "#") {
            path = String(path[..<fragment])
        }
        if let mark = path.firstIndex(of: "?") {
            let text = String(path[path.index(after: mark)...])
            path = String(path[..<mark])
            for pair in text.split(separator: "&") {
                let parts = pair.split(separator: "=", maxSplits: 1, omittingEmptySubsequences: false)
                guard let name = parts.first.map(String.init)?.removingPercentEncoding, !name.isEmpty else {
                    continue
                }
                let value = parts.count > 1 ? String(parts[1]).replacingOccurrences(of: "+", with: " ") : ""
                query[name] = value.removingPercentEncoding ?? value
            }
        }
        if let scheme = path.range(of: "://") {
            let rest = path[scheme.upperBound...]
            path = rest.firstIndex(of: "/").map { String(rest[$0...]) } ?? ""
        }
        self.components = path.split(separator: "/").map { String($0).removingPercentEncoding ?? String($0) }
        self.query = query
    }

    /// The parts after `/config/<panel>`, when the address is under that panel of the settings:
    /// `[]` for the panel's own address.
    public func parts(underConfigPanel panel: String) -> [String]? {
        guard components.count >= 2, components[0] == "config", components[1] == panel else {
            return nil
        }
        return Array(components.dropFirst(2))
    }

    /// The address written back: the path, then the query sorted by name so it is always written
    /// the same way.
    public var address: String {
        let allowed = CharacterSet.urlPathAllowed.subtracting(CharacterSet(charactersIn: "/?#"))
        let path = "/" + components.map { $0.addingPercentEncoding(withAllowedCharacters: allowed) ?? $0 }
            .joined(separator: "/")
        guard !query.isEmpty else {
            return path
        }
        let valueAllowed = CharacterSet.urlQueryAllowed.subtracting(CharacterSet(charactersIn: "&=+#?"))
        let pairs = query.sorted { $0.key < $1.key }.map { name, value in
            let name = name.addingPercentEncoding(withAllowedCharacters: valueAllowed) ?? name
            let value = value.addingPercentEncoding(withAllowedCharacters: valueAllowed) ?? value
            return "\(name)=\(value)"
        }
        return path + "?" + pairs.joined(separator: "&")
    }

    /// The address of a page under a panel of the settings.
    public static func config(_ panel: String, _ parts: String..., query: [String: String?] = [:]) -> String {
        IntegrationAddress(
            components: ["config", panel] + parts,
            query: query.compactMapValues { $0 }
        ).address
    }
}
