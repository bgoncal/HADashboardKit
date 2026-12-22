import Foundation

/// A webhook of the server that Cloud gives a public address (`CloudWebhook`).
public struct CloudWebhook: Identifiable, Equatable, Sendable {
    public var webhookId: String
    public var cloudhookId: String
    public var cloudhookURL: String
    /// Made by an integration, which manages it.
    public var isManaged: Bool

    public var id: String {
        webhookId
    }

    public init(webhookId: String, cloudhookId: String = "", cloudhookURL: String = "", isManaged: Bool = false) {
        self.webhookId = webhookId
        self.cloudhookId = cloudhookId
        self.cloudhookURL = cloudhookURL
        self.isManaged = isManaged
    }

    public init?(value: HADashboardValue) {
        guard let webhookId = value["webhook_id"]?.stringValue else {
            return nil
        }
        self.init(
            webhookId: webhookId,
            cloudhookId: value["cloudhook_id"]?.stringValue ?? "",
            cloudhookURL: value["cloudhook_url"]?.stringValue ?? "",
            isManaged: value["managed"]?.boolValue ?? false
        )
    }
}
