import Foundation

/// What the Supervisor finds wrong with the installation (`HassioResolution` of
/// `/resolution/info`): the reasons it is unhealthy, and the reasons it is unsupported.
public struct SupervisorResolution: Equatable, Sendable {
    public var unhealthy: [String]
    public var unsupported: [String]

    public init(unhealthy: [String] = [], unsupported: [String] = []) {
        self.unhealthy = unhealthy
        self.unsupported = unsupported
    }

    public init(value: HADashboardValue) {
        self.init(
            unhealthy: value["unhealthy"]?.stringArrayValue ?? [],
            unsupported: value["unsupported"]?.stringArrayValue ?? []
        )
    }

    /// Where a reason is explained (`documentationUrlForVersion` with
    /// `/more-info/unhealthy/<reason>` or `/more-info/unsupported/<reason>`; `privileged` is
    /// explained under unsupported either way, `UNHEALTHY_REASON_URL`).
    public static func documentationURL(reason: String, isUnhealthy: Bool, version: String?) -> String {
        let kind = isUnhealthy && reason != "privileged" ? "unhealthy" : "unsupported"
        return DocumentationAddress.url(version: version, path: "/more-info/\(kind)/\(reason)")
    }
}
