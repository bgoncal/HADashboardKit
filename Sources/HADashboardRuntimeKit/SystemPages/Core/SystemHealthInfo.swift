import Foundation

/// What the integrations say of the system's health (`SystemHealthInfo`), as the subscription
/// builds it up (`subscribeSystemHealthInfo`): everything known at once, then each check as it
/// ends.
public struct SystemHealthInfo: Equatable, Sendable {
    /// An integration's part: its checks by key, and where it is managed when it says.
    public struct Domain: Equatable, Sendable {
        public var manageURL: String?
        public var info: [String: SystemHealthValue]

        public init(manageURL: String? = nil, info: [String: SystemHealthValue] = [:]) {
            self.manageURL = manageURL
            self.info = info
        }
    }

    public var domains: [String: Domain]

    public init(domains: [String: Domain] = [:]) {
        self.domains = domains
    }

    /// Home Assistant's own part, which is listed first and without a heading.
    public static let homeAssistant = "homeassistant"

    /// Takes a message of the subscription in. `true` once the server said there is no more.
    public mutating func apply(_ event: HADashboardValue) -> Bool {
        switch SystemHealthEventKind(rawValue: event["type"]?.stringValue ?? "") ?? .unknown {
        case .initial:
            domains = (event["data"]?.objectValue ?? [:]).mapValues { domain in
                Domain(
                    manageURL: domain["manage_url"]?.stringValue,
                    info: (domain["info"]?.objectValue ?? [:]).mapValues(SystemHealthValue.init(value:))
                )
            }
            return false
        case .update:
            guard let domain = event["domain"]?.stringValue, let key = event["key"]?.stringValue else {
                return false
            }
            let value = event["success"]?.boolValue == false ? event["error"] : event["data"]
            domains[domain, default: Domain()].info[key] = SystemHealthValue(value: value ?? .null)
            return false
        case .finish:
            return true
        case .unknown:
            return false
        }
    }

    /// The integrations in the order they are listed (`sortKeys`): Home Assistant first, then by
    /// domain.
    public var sortedDomains: [String] {
        domains.keys.sorted { one, other in
            if one == Self.homeAssistant || other == Self.homeAssistant {
                return one == Self.homeAssistant && other != Self.homeAssistant
            }
            return one < other
        }
    }

    /// The keys Home Assistant's own part is written in, as the server sends them; an answer read
    /// into a dictionary has lost the order, so it is put back.
    private static let homeAssistantKeys = [
        "version", "installation_type", "dev", "hassio", "docker", "container_arch", "user", "virtualenv",
        "python_version", "os_name", "os_version", "arch", "timezone", "config_dir",
    ]

    /// An integration's checks in the order they are listed: Home Assistant's as the server
    /// writes them, any other's by key.
    public func sortedKeys(of domain: String) -> [String] {
        let keys = (domains[domain]?.info ?? [:]).keys
        guard domain == Self.homeAssistant else {
            return keys.sorted()
        }
        let known = Self.homeAssistantKeys.filter(keys.contains)
        return known + keys.filter { !known.contains($0) }.sorted()
    }

    /// The report the dialog copies (`_copyInfo`): Markdown, Home Assistant's part as a table and
    /// each other integration's folded under its name.
    public func report(integrationName: (String) -> String, formatDate: (Date) -> String) -> String {
        var homeAssistantContent = ""
        var parts: [String] = []
        for domain in sortedDomains {
            var lines = [domain == Self.homeAssistant ? "" : "<details><summary>\(integrationName(domain))</summary>\n"]
            for (index, key) in sortedKeys(of: domain).enumerated() {
                let value = domains[domain]?.info[key]?.reportText(formatDate: formatDate) ?? ""
                lines.append(index == 0 ? "\(key) | \(value)\n-- | --" : "\(key) | \(value)")
            }
            if domain == Self.homeAssistant {
                homeAssistantContent = lines.joined(separator: "\n")
            } else {
                lines.append("</details>")
                parts.append(lines.joined(separator: "\n"))
            }
        }
        return "## System Information\n\(homeAssistantContent)\n\n\(parts.joined(separator: "\n\n"))"
    }
}
