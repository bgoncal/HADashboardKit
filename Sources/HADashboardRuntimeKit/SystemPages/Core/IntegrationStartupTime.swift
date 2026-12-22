import Foundation

/// How long an integration's setup took, for the integration startup times' list
/// (`integrations-startup-time`): every integration, the slowest first, those the server gives no
/// time for last.
public struct IntegrationStartupTime: Equatable, Identifiable, Sendable {
    public var domain: String
    public var seconds: Double?

    public var id: String { domain }

    public init(domain: String, seconds: Double?) {
        self.domain = domain
        self.seconds = seconds
    }

    /// The integrations of an `integration/setup_info` answer, in the list's order.
    public static func list(from value: HADashboardValue) -> [IntegrationStartupTime] {
        (value.arrayValue ?? [])
            .compactMap { setup in
                setup["domain"]?.stringValue.map {
                    IntegrationStartupTime(domain: $0, seconds: setup["seconds"]?.doubleValue)
                }
            }
            .sorted { one, other in
                switch (one.seconds, other.seconds) {
                case let (first?, second?): first == second ? one.domain < other.domain : first > second
                case (nil, nil): one.domain < other.domain
                case (nil, _): false
                case (_, nil): true
                }
            }
    }

    /// The time as the list writes it: two decimals (`toFixed(2)`) and the unit.
    public var text: String? {
        seconds.map { String(format: "%.2f s", $0) }
    }

    /// Where the integration is documented: Home Assistant's site for a built-in one, the
    /// address its manifest gives otherwise; `nil` when the manifests have neither.
    public func documentationURL(manifests: HADashboardValue, version: String?) -> String? {
        guard let manifest = (manifests.arrayValue ?? []).first(where: { $0["domain"]?.stringValue == domain }) else {
            return nil
        }
        if manifest["is_built_in"]?.boolValue == true {
            return DocumentationAddress.url(version: version, path: "/integrations/\(domain)")
        }
        return manifest["documentation"]?.stringValue.flatMap { $0.isEmpty ? nil : $0 }
    }
}
