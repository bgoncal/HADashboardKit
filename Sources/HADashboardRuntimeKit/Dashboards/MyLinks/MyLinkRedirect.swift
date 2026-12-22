import Foundation

/// One entry of the frontend's map of My links (`Redirect` of `src/panels/my/ha-panel-my.ts`):
/// where `https://my.home-assistant.io/redirect/<key>` leads on the server, what the server has to
/// run for it, and what it reads from the link.
public struct MyLinkRedirect: Equatable, Sendable {
    /// The last part of the link: `config_flow_start`.
    public let key: String
    /// The frontend address it leads to (`redirect`), before the link's parameters are added.
    public let redirect: String
    /// The integration the server has to have loaded (`component`).
    public let component: String?
    /// Whether the address is not one of the frontend's own pages (`navigate_outside_spa`): the
    /// browser loads it from the server instead.
    public let leavesFrontend: Bool
    /// What is read from the link (`params`), in the order it is handed on.
    public let params: [MyLinkParameter]
    /// What is read from the link when it is there (`optional_params`).
    public let optionalParams: [MyLinkParameter]

    public init(
        _ key: String,
        to redirect: String,
        component: String? = nil,
        leavesFrontend: Bool = false,
        params: [MyLinkParameter] = [],
        optionalParams: [MyLinkParameter] = []
    ) {
        self.key = key
        self.redirect = redirect
        self.component = component
        self.leavesFrontend = leavesFrontend
        self.params = params
        self.optionalParams = optionalParams
    }

    /// The redirect of a key, when the frontend knows it (`getRedirect`).
    public static func redirect(forKey key: String) -> MyLinkRedirect? {
        byKey[key]
    }

    private static let byKey = Dictionary(all.map { ($0.key, $0) }, uniquingKeysWith: { first, _ in first })

    /// What the companion app's own settings are written as, in place of an address
    /// (`companion_app`).
    public static let appConfiguration = "#external-app-configuration"
    /// The component that stands for the Supervisor, whose absence has its own words.
    public static let supervisorComponent = "hassio"
    /// The integrations the frontend offers to set up when a link needs one that is not there
    /// (`PROTOCOL_INTEGRATIONS`).
    public static let protocolIntegrations = ["zha", "zwave_js", "matter"]
}
