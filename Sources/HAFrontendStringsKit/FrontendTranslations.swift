/// Where ``FrontendStrings`` finds the frontend's strings in the user's language.
public struct FrontendTranslations {
    /// The language of the texts, for its plural forms: `nl`, `pt-BR`.
    public var language: String
    /// The frontend's text of a key such as `ui.common.save`, as the frontend writes it, or `nil`
    /// for the English.
    public var text: (_ key: String) -> String?

    public init(language: String, text: @escaping (_ key: String) -> String?) {
        self.language = language
        self.text = text
    }

    public static let english = FrontendTranslations(language: "en") { _ in nil }
}
