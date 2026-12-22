import Foundation

/// The webhooks the Cloud page lists (`cloud-webhooks._fetchData`): the ones Cloud can serve, the
/// companion apps' apart from the others.
public struct CloudWebhookList: Equatable, Sendable {
    /// The webhooks of integrations and automations.
    public var custom: [Webhook]
    /// The webhooks the companion apps made, one a device.
    public var mobile: [Webhook]

    public init(custom: [Webhook] = [], mobile: [Webhook] = []) {
        self.custom = custom
        self.mobile = mobile
    }

    public init(webhooks: [Webhook]) {
        let relevant = webhooks.filter(\.isActiveCloudWebhook)
        self.init(custom: relevant.filter { !$0.isMobileApp }, mobile: relevant.filter(\.isMobileApp))
    }

    public var isEmpty: Bool {
        custom.isEmpty && mobile.isEmpty
    }

    public func webhook(_ id: String) -> Webhook? {
        (custom + mobile).first { $0.webhookId == id }
    }

    /// How many webhooks Cloud serves (`webhooks_active` of the account page): the ones it can
    /// serve that have a cloudhook.
    public static func activeCount(of webhooks: [Webhook], cloudhooks: [String: CloudWebhook]) -> Int {
        webhooks.filter { $0.isActiveCloudWebhook && cloudhooks[$0.webhookId] != nil }.count
    }
}
