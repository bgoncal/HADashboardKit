public extension FrontendStrings {
    /// Set once, by the host, before anything is drawn.
    static var translations = FrontendTranslations.english
}

extension FrontendStrings {
    /// A string in the user's language, with its arguments filled in.
    ///
    /// The translations are the frontend's, and a few have an argument the English does not. Nothing
    /// would fill that in, so those read in English.
    static func text(_ key: String, _ english: String, _ values: [String: CustomStringConvertible] = [:]) -> String {
        guard let translation = translations.text(key),
              FrontendMessageFormatter.arguments(in: translation).isSubset(of: values.keys) else {
            return FrontendMessageFormatter(language: "en").string(from: english, values: values)
        }
        return FrontendMessageFormatter(language: translations.language).string(from: translation, values: values)
    }
}
