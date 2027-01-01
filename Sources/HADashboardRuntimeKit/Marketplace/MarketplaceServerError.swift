import Foundation

/// Why a command of the Marketplace failed. The server names the sentence to show in its
/// translations, and has it in its own language too (`websocketErrorMessage`).
public struct MarketplaceServerError: Error, Equatable, Sendable {
    public var code: MarketplaceErrorCode
    public var message: String?
    /// The key of the translated sentence, `component.<domain>.exceptions.<key>.message`.
    public var translationKey: String?
    public var translationPlaceholders: [String: String]

    public init(
        code: MarketplaceErrorCode = .unknown,
        message: String? = nil,
        translationKey: String? = nil,
        translationPlaceholders: [String: String] = [:]
    ) {
        self.code = code
        self.message = message
        self.translationKey = translationKey
        self.translationPlaceholders = translationPlaceholders
    }

    /// The `error` object of the server's answer.
    public init(value: HADashboardValue) {
        let key: String? = if let domain = value["translation_domain"]?.stringValue,
                              let name = value["translation_key"]?.stringValue {
            "component.\(domain).exceptions.\(name).message"
        } else {
            nil
        }
        self.init(
            code: MarketplaceErrorCode(value["code"]?.stringValue),
            message: value["message"]?.stringValue,
            translationKey: key,
            translationPlaceholders: (value["translation_placeholders"]?.objectValue ?? [:])
                .compactMapValues { $0.stringValue ?? $0.intValue.map(String.init) }
        )
    }

    /// What to tell about it: the translated sentence, else the server's own, `nil` when it has none.
    public func text(translate: (_ key: String, _ placeholders: [String: String]) -> String?) -> String? {
        if let translationKey, let translated = translate(translationKey, translationPlaceholders),
           !translated.isEmpty {
            return translated
        }
        return message.flatMap { $0.isEmpty ? nil : $0 }
    }
}
