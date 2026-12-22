import Foundation

/// A preview feature an integration offers in Home Assistant Labs (`LabPreviewFeature` of
/// `labs/list`).
public struct LabPreviewFeature: Equatable, Identifiable, Sendable {
    public var previewFeature: String
    public var domain: String
    public var isEnabled: Bool
    public var isBuiltIn: Bool
    public var feedbackURL: String?
    public var learnMoreURL: String?
    public var reportIssueURL: String?

    /// `<domain>.<preview_feature>`, as the frontend identifies one.
    public var id: String {
        "\(domain).\(previewFeature)"
    }

    public init(
        previewFeature: String,
        domain: String,
        isEnabled: Bool = false,
        isBuiltIn: Bool = true,
        feedbackURL: String? = nil,
        learnMoreURL: String? = nil,
        reportIssueURL: String? = nil
    ) {
        self.previewFeature = previewFeature
        self.domain = domain
        self.isEnabled = isEnabled
        self.isBuiltIn = isBuiltIn
        self.feedbackURL = feedbackURL
        self.learnMoreURL = learnMoreURL
        self.reportIssueURL = reportIssueURL
    }

    /// A feature of the `labs/list` answer; `nil` for one without its names.
    public init?(value: HADashboardValue) {
        guard let previewFeature = value["preview_feature"]?.stringValue,
              let domain = value["domain"]?.stringValue else {
            return nil
        }
        self.init(
            previewFeature: previewFeature,
            domain: domain,
            isEnabled: value["enabled"]?.boolValue ?? false,
            isBuiltIn: value["is_built_in"]?.boolValue ?? true,
            feedbackURL: Self.httpURL(value["feedback_url"]),
            learnMoreURL: Self.httpURL(value["learn_more_url"]),
            reportIssueURL: Self.httpURL(value["report_issue_url"])
        )
    }

    /// The features of a `labs/list` answer.
    public static func features(in value: HADashboardValue) -> [LabPreviewFeature] {
        (value["features"]?.arrayValue ?? []).compactMap(LabPreviewFeature.init(value:))
    }

    /// The features in the order the page lists them (`_sortedPreviewFeatures`): by their
    /// integration's name, the frontend's winter mode last.
    public static func sorted(
        _ features: [LabPreviewFeature],
        integrationName: (String) -> String
    ) -> [LabPreviewFeature] {
        features.sorted { one, other in
            if one.isWinterMode != other.isWinterMode {
                return other.isWinterMode
            }
            return integrationName(one.domain).localizedCompare(integrationName(other.domain)) == .orderedAscending
        }
    }

    private var isWinterMode: Bool {
        domain == "frontend" && previewFeature == "winter_mode"
    }

    /// A link the server gives, when it is an `http` or `https` address (`sanitizeHttpUrl`).
    private static func httpURL(_ value: HADashboardValue?) -> String? {
        guard let text = value?.stringValue, let scheme = URL(string: text)?.scheme?.lowercased(),
              scheme == "http" || scheme == "https" else {
            return nil
        }
        return text
    }

    /// The fields `labs/update` is sent with (`labsUpdatePreviewFeature`): whether to back up
    /// first only when it was asked.
    static func update(
        domain: String,
        previewFeature: String,
        enabled: Bool,
        createBackup: Bool?
    ) -> HADashboardValue {
        var fields: [String: HADashboardValue] = [
            "domain": .string(domain),
            "preview_feature": .string(previewFeature),
            "enabled": .bool(enabled),
        ]
        if let createBackup {
            fields["create_backup"] = .bool(createBackup)
        }
        return .object(fields)
    }
}
