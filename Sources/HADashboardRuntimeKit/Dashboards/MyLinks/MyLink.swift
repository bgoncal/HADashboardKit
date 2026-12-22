import Foundation

/// A My link as it comes in: the redirect's key and the parameters after it. Read from the public
/// link (`https://my.home-assistant.io/redirect/<key>/?domain=hue`) or from the address the site
/// sends the frontend to (`/_my_redirect/<key>?domain=hue`).
public struct MyLink: Equatable, Sendable {
    public let key: String
    /// The link's parameters, the last one said winning (`extractSearchParamsObject`).
    public let query: [String: String]

    public init(key: String, query: [String: String] = [:]) {
        self.key = key
        self.query = query
    }

    /// The site that hands out My links.
    public static let host = "my.home-assistant.io"
    /// The first part of a public link's path.
    public static let publicPrefix = "redirect"
    /// The panel the frontend resolves them in (`MY_REDIRECT_PANEL`).
    public static let panel = "_my_redirect"

    /// Reads a public link. `nil` for any other address, the site's other pages among them.
    public init?(url: URL) {
        guard let components = URLComponents(url: url, resolvingAgainstBaseURL: false),
              let scheme = components.scheme?.lowercased(), scheme == "https" || scheme == "http",
              components.host?.lowercased() == Self.host else {
            return nil
        }
        self.init(path: components.percentEncodedPath, prefix: Self.publicPrefix, query: components.percentEncodedQuery)
    }

    /// Reads a frontend address under `/_my_redirect`. `nil` for any other.
    public init?(address: String) {
        let withoutFragment = address.prefix { $0 != "#" }
        let parts = withoutFragment.split(separator: "?", maxSplits: 1, omittingEmptySubsequences: false)
        self.init(
            path: parts.first.map(String.init) ?? "",
            prefix: Self.panel,
            query: parts.count > 1 ? String(parts[1]) : nil
        )
    }

    private init?(path: String, prefix: String, query: String?) {
        let lead = "/" + prefix
        guard path.hasPrefix(lead) else {
            return nil
        }
        // What the frontend's router hands the panel: the path after its own, `/config_flow_start`.
        let tail = String(path.dropFirst(lead.count))
        guard tail.isEmpty || tail.hasPrefix("/") else {
            return nil
        }
        // `path.substring(1, path.endsWith("/") ? path.length - 1 : undefined)`
        var key = String(tail.dropFirst())
        if key.hasSuffix("/") {
            key.removeLast()
        }
        self.init(key: key, query: MyLinkQuery.parse(query ?? ""))
    }
}
