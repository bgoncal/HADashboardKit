import Foundation

/// Where a My link leads on the server: a frontend address, with the link's parameters.
public struct MyLinkDestination: Equatable, Sendable {
    /// The key of the redirect that led here.
    public let key: String
    /// `/config/integrations/dashboard/add?domain=hue`.
    public let address: String
    /// Whether the address is not a page of the frontend (`navigate_outside_spa`, as the OAuth
    /// callback is): it is loaded from the server.
    public let leavesFrontend: Bool

    public init(key: String, address: String, leavesFrontend: Bool = false) {
        self.key = key
        self.address = address
        self.leavesFrontend = leavesFrontend
    }

    /// The panel the address is in: `config` for `/config/logs?provider=supervisor`.
    public var panel: String {
        let path = address.prefix { $0 != "?" && $0 != "#" }
        return path.split(separator: "/").first.map(String.init) ?? ""
    }

    /// Whether only administrators are shown the page. The map itself does not say: the frontend
    /// leaves it to the panel the address is in, and the settings (`config`) are the built-in panel
    /// the server registers for administrators only.
    public var requiresAdmin: Bool {
        Self.adminPanels.contains(panel)
    }

    /// The built-in panels the server registers with `require_admin`.
    public static let adminPanels: Set<String> = ["config"]
}
