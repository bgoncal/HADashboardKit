import Foundation

/// The addresses Home Assistant shares with other devices, as they are edited (`ha-config-url-form`):
/// the one for the internet, which Home Assistant Link can provide, and the one for the local
/// network, which Home Assistant can work out. The rules are the frontend's.
public struct NetworkURLForm: Equatable, Sendable {
    /// What `network/url` answered.
    public var internalURL: String?
    public var externalURL: String?
    public var cloudURL: String?
    /// What is typed for each, used when it is set by hand.
    public var customInternalURL: String
    public var customExternalURL: String
    /// Whether the address for the internet is typed, rather than Home Assistant Link's.
    public var showsCustomExternalURL: Bool
    /// Whether the address for the local network is typed, rather than worked out.
    public var showsCustomInternalURL: Bool
    /// Whether "Use Home Assistant Link" is on.
    public var usesCloud: Bool
    /// Whether the settings can be changed: not when they are written in `configuration.yaml`.
    public var canEdit: Bool
    /// Whether the user is logged in to Home Assistant Link.
    public var hasCloud: Bool
    /// Whether Home Assistant Link's remote connection is on and paid for.
    public var isRemoteEnabled: Bool
    /// Whether the server serves HTTPS, as Home Assistant Link's status says.
    public var usesHTTPS: Bool
    /// Whether the `cloud` integration is loaded, to offer a trial when not logged in.
    public var isCloudLoaded: Bool

    /// The form over what the server answered.
    /// - Parameters:
    ///   - urls: `network/url`.
    ///   - configuration: `get_config` (`external_url`, `internal_url`, `config_source`, `components`).
    ///   - cloudStatus: `cloud/status`; `nil` when the `cloud` integration is not loaded.
    public init(urls: HADashboardValue?, configuration: HADashboardValue?, cloudStatus: HADashboardValue?) {
        let internalURL = urls?["internal"]?.stringValue
        let externalURL = urls?["external"]?.stringValue
        let cloudURL = urls?["cloud"]?.stringValue
        let configuredExternal = configuration?["external_url"]?.stringValue.flatMap { $0.isEmpty ? nil : $0 }
        let configuredInternal = configuration?["internal_url"]?.stringValue.flatMap { $0.isEmpty ? nil : $0 }
        let isLoggedIn = cloudStatus?["logged_in"]?.boolValue ?? false
        self.internalURL = internalURL
        self.externalURL = externalURL
        self.cloudURL = cloudURL
        self.customInternalURL = internalURL ?? ""
        self.customExternalURL = externalURL ?? ""
        self.usesCloud = cloudURL == externalURL && configuredExternal == nil
        self.showsCustomInternalURL = configuredInternal != nil
        self.showsCustomExternalURL = !(isLoggedIn && configuredExternal == nil)
        self.canEdit = ["storage", "default"].contains(configuration?["config_source"]?.stringValue ?? "")
        self.hasCloud = isLoggedIn
        self.isRemoteEnabled = isLoggedIn
            && (cloudStatus?["active_subscription"]?.boolValue ?? false)
            && (cloudStatus?["prefs"]?["remote_enabled"]?.boolValue ?? false)
        self.usesHTTPS = cloudStatus?["http_use_ssl"]?.boolValue ?? false
        self.isCloudLoaded = (configuration?["components"]?.stringArrayValue ?? []).contains("cloud")
    }

    /// Turns "Use Home Assistant Link" on or off: off, the address is typed.
    public mutating func setUsesCloud(_ usesCloud: Bool) {
        self.usesCloud = usesCloud
        showsCustomExternalURL = !usesCloud
    }

    /// Turns "Automatic" on or off for the local network: off, the address is typed.
    public mutating func setInternalAutomatic(_ isAutomatic: Bool) {
        showsCustomInternalURL = !isAutomatic
    }

    /// The address for the internet the field shows.
    public var shownExternalURL: String {
        showsCustomExternalURL ? customExternalURL : (usesCloud ? cloudURL : externalURL) ?? ""
    }

    /// The address for the local network the field shows.
    public var shownInternalURL: String {
        showsCustomInternalURL ? customInternalURL : internalURL ?? ""
    }

    /// Whether to say that Home Assistant Link's remote connection is not enabled.
    public var showsRemoteNotEnabled: Bool {
        !showsCustomExternalURL && hasCloud && !isRemoteEnabled
    }

    /// Whether to link to Home Assistant Link's settings under the address it provides.
    public var showsManageCloud: Bool {
        !showsCustomExternalURL && hasCloud && isRemoteEnabled
    }

    /// Whether to offer a trial of Home Assistant Link: the integration is there, nobody is
    /// logged in.
    public var offersCloud: Bool {
        !hasCloud && isCloudLoaded
    }

    /// Whether the local address does not fit the server's certificate: there is none, it is not
    /// HTTPS, or it points at an IP address.
    public var showsHTTPSError: Bool {
        guard usesHTTPS else {
            return false
        }
        let url = shownInternalURL
        guard !url.isEmpty, url.hasPrefix("https://") else {
            return true
        }
        return URLComponents(string: url)?.host.map(NetworkAddressRules.isIPv4Address) ?? false
    }

    /// Whether an address typed by hand is one: empty, or `http(s)://host…`, as a `type="url"`
    /// field checks it.
    public static func isValid(_ url: String) -> Bool {
        guard !url.isEmpty else {
            return true
        }
        guard let components = URLComponents(string: url), let scheme = components.scheme?.lowercased() else {
            return false
        }
        return ["http", "https"].contains(scheme) && components.host?.isEmpty == false
    }

    /// Whether both addresses can be saved.
    public var isValid: Bool {
        (!showsCustomExternalURL || Self.isValid(customExternalURL))
            && (!showsCustomInternalURL || Self.isValid(customInternalURL))
    }

    /// What is saved: an address only where it is typed by hand, `nil` otherwise (the server then
    /// works it out, or uses Home Assistant Link's).
    public var saved: (external: String?, internal: String?) {
        (
            showsCustomExternalURL && !customExternalURL.isEmpty ? customExternalURL : nil,
            showsCustomInternalURL && !customInternalURL.isEmpty ? customInternalURL : nil
        )
    }

    /// The `{protocol}` and `{port}` of the fields' placeholders: HTTPS when a certificate is set,
    /// the port only when it is not the scheme's own.
    /// - Parameter http: What `http/config` answered, when it did.
    public func placeholderParts(http: HTTPConfigState?) -> (scheme: String, port: String) {
        let isHTTPS = http?.stable["ssl_certificate"]?.stringValue?.isEmpty == false ? true : usesHTTPS
        let port = http?.stable["server_port"]?.intValue ?? http?.defaultConfig?["server_port"]?.intValue
        let shown = port.flatMap { $0 != (isHTTPS ? 443 : 80) ? ":\($0)" : nil } ?? ""
        return (isHTTPS ? "https" : "http", shown)
    }

    /// An address with what looks like a host name or an IP address hidden (`obfuscateUrl`).
    public static func obfuscated(_ url: String) -> String {
        if url.hasSuffix(".ui.nabu.casa") {
            return "https://•••••••••••••••••.ui.nabu.casa"
        }
        guard let pattern = try? NSRegularExpression(pattern: #"(?<=://)[\w-]+|(?<=\.)[\w-]+"#) else {
            return url
        }
        var hidden = url
        let range = NSRange(url.startIndex..., in: url)
        for match in pattern.matches(in: url, range: range).reversed() {
            if let swiftRange = Range(match.range, in: hidden) {
                hidden.replaceSubrange(swiftRange, with: String(repeating: "•", count: match.range.length))
            }
        }
        return hidden
    }
}
