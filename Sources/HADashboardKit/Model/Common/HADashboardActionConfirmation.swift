import Foundation

/// What an action asks before it runs: the frontend's `ConfirmationRestrictionConfig`.
public struct HADashboardActionConfirmation: Equatable, Sendable {
    /// The question. `nil` is the frontend's own, which names the action.
    public let text: String?
    public let title: String?
    public let confirmText: String?
    public let dismissText: String?
    /// The ids of the users who are not asked: `exemptions`.
    public let exemptedUserIds: [String]

    public init(
        text: String? = nil,
        title: String? = nil,
        confirmText: String? = nil,
        dismissText: String? = nil,
        exemptedUserIds: [String] = []
    ) {
        self.text = text
        self.title = title
        self.confirmText = confirmText
        self.dismissText = dismissText
        self.exemptedUserIds = exemptedUserIds
    }

    /// - Parameter value: an action's `confirmation`: `true` for the frontend's own question, or
    ///   a mapping with its words. `false` and nothing are no confirmation.
    init?(value: HADashboardValue?) {
        guard let value else {
            return nil
        }
        if let isOn = value.boolValue {
            guard isOn else {
                return nil
            }
            self.init()
            return
        }
        guard value.objectValue != nil else {
            return nil
        }
        self.init(
            text: value["text"]?.stringValue,
            title: value["title"]?.stringValue,
            confirmText: value["confirm_text"]?.stringValue,
            dismissText: value["dismiss_text"]?.stringValue,
            exemptedUserIds: (value["exemptions"]?.arrayValue ?? []).compactMap { $0["user"]?.stringValue }
        )
    }
}
