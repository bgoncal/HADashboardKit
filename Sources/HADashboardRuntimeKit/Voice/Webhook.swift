import Foundation

/// A webhook an integration or an automation listens on (`Webhook`, `webhook/list`).
public struct Webhook: Identifiable, Equatable, Sendable {
    public var webhookId: String
    public var domain: String
    public var name: String
    public var isLocalOnly: Bool
    public var allowedMethods: [String]

    public var id: String {
        webhookId
    }

    public init(
        webhookId: String,
        domain: String,
        name: String,
        isLocalOnly: Bool = false,
        allowedMethods: [String] = []
    ) {
        self.webhookId = webhookId
        self.domain = domain
        self.name = name
        self.isLocalOnly = isLocalOnly
        self.allowedMethods = allowedMethods
    }

    public init?(value: HADashboardValue) {
        guard let webhookId = value["webhook_id"]?.stringValue else {
            return nil
        }
        self.init(
            webhookId: webhookId,
            domain: value["domain"]?.stringValue ?? "",
            name: value["name"]?.stringValue ?? webhookId,
            isLocalOnly: value["local_only"]?.boolValue ?? false,
            allowedMethods: (value["allowed_methods"]?.arrayValue ?? []).compactMap(\.stringValue)
        )
    }

    /// The webhooks of a `webhook/list` answer.
    public static func list(from value: HADashboardValue) -> [Webhook] {
        (value.arrayValue ?? []).compactMap(Webhook.init(value:))
    }

    /// Whether Cloud can give it a public address (`isActiveCloudWebhook`): not one that only
    /// answers on the local network, nor what is left of a companion app that was removed.
    public var isActiveCloudWebhook: Bool {
        !isLocalOnly && (domain != "mobile_app" || name != "Deleted Webhook")
    }

    /// Made by a companion app, which the page lists apart.
    public var isMobileApp: Bool {
        domain == "mobile_app"
    }

    /// What its row is headed with (`cloud-webhooks._renderHookRow`): its name, and its integration
    /// where the name does not already say it.
    public var title: String {
        domain != name.lowercased() ? "\(name) (\(domain))" : name
    }

    /// The page of Home Assistant's documentation about it, under the site's root
    /// (`dialog-manage-cloudhook`'s `docsUrl`).
    public var documentationPath: String {
        domain == "automation" ? "/docs/automation/trigger/#webhook-trigger" : "/integrations/\(domain)/"
    }
}
