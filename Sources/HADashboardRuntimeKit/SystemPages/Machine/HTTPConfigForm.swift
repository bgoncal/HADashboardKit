import Foundation

/// The rules of the HTTP server's form (`ha-config-http-form`): what it shows of a configuration,
/// what it makes of what is typed, what it sends, and what it says of what the server refused.
public enum HTTPConfigForm {
    /// The server's "never ban": the form shows it as a switch of its own.
    public static let unlimitedLoginAttempts: Double = -1
    /// The form's switch for it, which is not a setting of the server.
    public static let unlimitedKey = "login_attempts_unlimited"

    /// A configuration with only the settings that can be changed (`stripHttpConfigMeta`): the
    /// metadata a fetched one carries is dropped, as the server refuses unknown keys.
    public static func strippingMeta(_ config: [String: HADashboardValue]) -> [String: HADashboardValue] {
        var stripped: [String: HADashboardValue] = [:]
        for field in HTTPConfigField.allCases {
            if let value = config[field.rawValue] {
                stripped[field.rawValue] = value
            }
        }
        return stripped
    }

    /// What the form shows of a configuration: `-1` login attempts as the "unlimited" switch and
    /// no number.
    public static func formData(_ config: [String: HADashboardValue]) -> [String: HADashboardValue] {
        var data = config
        let isUnlimited = config[HTTPConfigField.loginAttemptsThreshold.rawValue]?.doubleValue
            == unlimitedLoginAttempts
        data[unlimitedKey] = .bool(isUnlimited)
        if isUnlimited {
            data[HTTPConfigField.loginAttemptsThreshold.rawValue] = nil
        }
        return data
    }

    /// The configuration of what the form holds after a change (`_valueChanged`).
    /// - Parameters:
    ///   - previous: The configuration before the change.
    ///   - lastThreshold: The last number of login attempts typed, kept while "unlimited" is on to
    ///     be put back when it goes off; updated here.
    public static func config(
        fromFormData data: [String: HADashboardValue],
        previous: [String: HADashboardValue],
        lastThreshold: inout Double?
    ) -> [String: HADashboardValue] {
        var config = data
        let isUnlimited = config.removeValue(forKey: unlimitedKey)?.boolValue ?? false
        let threshold = HTTPConfigField.loginAttemptsThreshold.rawValue
        let before = previous[threshold]?.doubleValue
        if isUnlimited {
            if let before, before != unlimitedLoginAttempts {
                lastThreshold = before
            }
            config[threshold] = .number(unlimitedLoginAttempts)
        } else if before == unlimitedLoginAttempts {
            // Switched off: the last number comes back, or none, so that the field asks for one.
            config[threshold] = lastThreshold.map(HADashboardValue.number)
        }
        let peer = config[HTTPConfigField.sslPeerCertificate.rawValue]?.stringValue ?? ""
        let remote = HTTPConfigField.sslPeerCertificateRemote.rawValue
        if peer.isEmpty, config[remote]?.boolValue == true {
            config[remote] = false
        }
        return config
    }

    /// Whether the port differs from the kept one: clients lose their connection.
    public static func isPortChanged(stable: [String: HADashboardValue], config: [String: HADashboardValue]) -> Bool {
        stable[HTTPConfigField.serverPort.rawValue]?.doubleValue
            != config[HTTPConfigField.serverPort.rawValue]?.doubleValue
    }

    /// Whether the server is told to listen on specific addresses only.
    public static func hasListenAddresses(_ config: [String: HADashboardValue]) -> Bool {
        (config[HTTPConfigField.serverHost.rawValue]?.stringArrayValue ?? []).contains { !$0.isEmpty }
    }

    /// What is sent: empty entries of the lists dropped, an empty list left out so that the
    /// server applies its default (a cleared "listen addresses" would otherwise bind to nothing),
    /// and only the settings that can be changed.
    public static func submission(_ config: [String: HADashboardValue]) -> [String: HADashboardValue] {
        var sent: [String: HADashboardValue] = [:]
        for (key, value) in strippingMeta(config) {
            if let list = value.arrayValue {
                let filled = list.filter { $0.stringValue.map { !$0.isEmpty } ?? !$0.isNull }
                if !filled.isEmpty {
                    sent[key] = .array(filled)
                }
            } else if !value.isNull, value.stringValue != "" {
                // A cleared text field holds nothing, as the frontend's does.
                sent[key] = value
            }
        }
        return sent
    }

    /// What is wrong with what is typed, by field, before anything is sent: the checks the
    /// frontend's fields make (a port, a number of attempts, addresses and networks).
    public static func invalidFields(_ config: [String: HADashboardValue]) -> Set<HTTPConfigField> {
        var invalid: Set<HTTPConfigField> = []
        let port = config[HTTPConfigField.serverPort.rawValue]?.doubleValue
        if port.map({ $0 < 1 || $0 > 65535 || $0.rounded() != $0 }) ?? true {
            invalid.insert(.serverPort)
        }
        let threshold = config[HTTPConfigField.loginAttemptsThreshold.rawValue]?.doubleValue
        if threshold != unlimitedLoginAttempts, threshold.map({ $0 < 1 || $0 > 1000 }) ?? true {
            invalid.insert(.loginAttemptsThreshold)
        }
        func entries(_ field: HTTPConfigField) -> [String] {
            (config[field.rawValue]?.stringArrayValue ?? []).filter { !$0.isEmpty }
        }
        if !entries(.trustedProxies).allSatisfy(NetworkAddressRules.isAddressOrNetwork) {
            invalid.insert(.trustedProxies)
        }
        if !entries(.serverHost).allSatisfy(NetworkAddressRules.isAddressOrHostname) {
            invalid.insert(.serverHost)
        }
        return invalid
    }

    /// Where Home Assistant will be reached once it has restarted with a configuration whose
    /// scheme or port differs, for whoever is still at the old address (`_newAddressUrl`).
    /// `nil` when the address does not change, when the server is reached through Home Assistant
    /// Link, or when it is not reached on the old port (a reverse proxy, most likely).
    public static func newAddress(
        current: URL,
        stable: [String: HADashboardValue],
        config: [String: HADashboardValue]
    ) -> URL? {
        guard let host = current.host, !host.hasSuffix("nabu.casa") else {
            return nil
        }
        func isHTTPS(_ config: [String: HADashboardValue]) -> Bool {
            config[HTTPConfigField.sslCertificate.rawValue]?.stringValue?.isEmpty == false
        }
        func port(_ config: [String: HADashboardValue]) -> Int {
            config[HTTPConfigField.serverPort.rawValue]?.intValue ?? (isHTTPS(config) ? 443 : 80)
        }
        let (oldHTTPS, newHTTPS) = (isHTTPS(stable), isHTTPS(config))
        let (oldPort, newPort) = (port(stable), port(config))
        guard oldHTTPS != newHTTPS || oldPort != newPort else {
            return nil
        }
        let currentPort = current.port ?? (current.scheme?.lowercased() == "https" ? 443 : 80)
        guard currentPort == oldPort else {
            return nil
        }
        var components = URLComponents()
        components.scheme = newHTTPS ? "https" : "http"
        components.host = host
        if newPort != (newHTTPS ? 443 : 80) {
            components.port = newPort
        }
        components.path = "/"
        return components.url
    }

    /// What to say of a refusal, and which field it is about (`_handleSaveError`): the server's
    /// validation errors read "<reason> @ data['config']['<field>'][<index>]", the path is
    /// dropped from what is shown and the deepest setting it names is the field.
    public static func failure(code: String?, message: String?) -> (message: String?, field: HTTPConfigField?) {
        guard let raw = message, !raw.isEmpty else {
            return (nil, code == "invalid_ssl_peer_certificate" ? .sslPeerCertificate : nil)
        }
        let stripped = raw.replacingOccurrences(
            of: #"\s*@\s*data(\['[^']*'\]|\[\d+\])+"#,
            with: "",
            options: .regularExpression
        ).trimmingCharacters(in: .whitespaces)
        var field: HTTPConfigField?
        if code == "invalid_ssl_peer_certificate" {
            field = .sslPeerCertificate
        } else if let pattern = try? NSRegularExpression(pattern: #"\['([^']+)'\]"#) {
            let names = pattern.matches(in: raw, range: NSRange(raw.startIndex..., in: raw)).compactMap { match in
                Range(match.range(at: 1), in: raw).map { String(raw[$0]) }
            }
            field = names.reversed().lazy.compactMap(HTTPConfigField.init(rawValue:)).first
        }
        return (stripped.isEmpty ? raw : stripped, field)
    }

    /// The form's schema, as the frontend's `SCHEMA` writes it, for the kit's form to draw: the
    /// port, then the sections that fold away (SSL/TLS, reverse proxy, IP banning, more options).
    /// The fields' labels and helpers are the caller's, by field name.
    /// - Parameters:
    ///   - isUnlimited: Whether "unlimited login attempts" is on: the number is then left out.
    ///   - hasPeerCertificate: Whether a peer certificate is set: requiring it remotely is
    ///     disabled without one.
    ///   - sectionTitle: A section's title, by its name (`ssl`, `reverse_proxy`, `ip_banning`,
    ///     `advanced`).
    ///   - profile: A TLS profile's name and what it is for.
    public static func schema(
        isUnlimited: Bool,
        hasPeerCertificate: Bool,
        sectionTitle: (String) -> String,
        profile: (HTTPSSLProfile) -> (label: String, description: String)
    ) -> HADashboardValue {
        func section(_ name: String, _ fields: [HADashboardValue]) -> HADashboardValue {
            [
                "name": .string(name),
                "type": "expandable",
                "flatten": true,
                "title": .string(sectionTitle(name)),
                "schema": .array(fields),
            ]
        }
        func field(
            _ field: HTTPConfigField,
            _ selector: HADashboardValue,
            isDisabled: Bool = false
        ) -> HADashboardValue {
            var value: [String: HADashboardValue] = ["name": .string(field.rawValue), "selector": selector]
            if isDisabled {
                value["disabled"] = true
            }
            return .object(value)
        }
        let boolean: HADashboardValue = ["boolean": [:]]
        let text: HADashboardValue = ["text": [:]]
        let texts: HADashboardValue = ["text": ["multiple": true]]
        let profiles: [HADashboardValue] = HTTPSSLProfile.offered.map { offered in
            let words = profile(offered)
            return [
                "value": .string(offered.rawValue),
                "label": .string(words.label),
                "description": .string(words.description),
            ]
        }
        var banning: [HADashboardValue] = [
            field(.ipBanEnabled, boolean),
            ["name": .string(unlimitedKey), "selector": boolean],
        ]
        if !isUnlimited {
            banning.append([
                "name": .string(HTTPConfigField.loginAttemptsThreshold.rawValue),
                "required": true,
                "selector": ["number": ["min": 1, "max": 1000, "mode": "box"]],
            ])
        }
        return [
            [
                "name": .string(HTTPConfigField.serverPort.rawValue),
                "required": true,
                "selector": ["number": ["min": 1, "max": 65535, "mode": "box"]],
            ],
            section("ssl", [
                field(.sslCertificate, text),
                field(.sslKey, text),
                field(.sslPeerCertificate, text),
                field(.sslPeerCertificateRemote, boolean, isDisabled: !hasPeerCertificate),
                field(.sslProfile, ["select": ["mode": "box", "box_max_columns": 1, "options": .array(profiles)]]),
            ]),
            section("reverse_proxy", [
                field(.useXForwardedFor, boolean),
                field(.trustedProxies, texts),
            ]),
            section("ip_banning", banning),
            section("advanced", [
                field(.serverHost, texts),
                field(.corsAllowedOrigins, texts),
                field(.useXFrameOptions, boolean),
            ]),
        ]
    }
}
