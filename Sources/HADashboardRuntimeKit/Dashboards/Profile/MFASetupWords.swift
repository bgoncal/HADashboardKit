import Foundation

/// The words of a multi-factor authentication module's set-up, which are the server's
/// (`component.auth.mfa_setup.<handler>.…` of the `mfa_setup` translations of `auth`), looked up
/// the way `ha-mfa-module-setup-flow` does.
public struct MFASetupWords: Equatable, Sendable {
    public let translations: [String: String]

    public init(translations: [String: String] = [:]) {
        self.translations = translations
    }

    /// Reads the answer to `frontend/get_translations`.
    public init(value: HADashboardValue?) {
        let resources = value?["resources"]?.objectValue ?? value?.objectValue ?? [:]
        self.init(translations: resources.compactMapValues(\.stringValue))
    }

    /// The category and the integration the words are asked under.
    public static let category = FrontendTranslationCategory.mfaSetup
    public static let integration = "auth"

    private func text(_ handler: String, _ key: String, _ placeholders: [String: String] = [:]) -> String? {
        translations["component.auth.mfa_setup.\(handler).\(key)"].map { text in
            placeholders.reduce(text) { $0.replacingOccurrences(of: "{\($1.key)}", with: $1.value) }
        }
    }

    public func title(handler: String, stepId: String) -> String? {
        text(handler, "step.\(stepId).title")
    }

    /// What a step says, its placeholders filled in but for the QR code, which is drawn: the text
    /// before it and the text after it.
    public func description(handler: String, stepId: String, placeholders: [String: String])
        -> (before: String, hasQRCode: Bool, after: String) {
        var filled = placeholders
        filled[Self.qrCodePlaceholder] = nil
        let text = text(handler, "step.\(stepId).description", filled) ?? ""
        let parts = text.components(separatedBy: "{\(Self.qrCodePlaceholder)}")
        guard parts.count > 1 else {
            return (text, false, "")
        }
        let trim = { (part: String) in part.trimmingCharacters(in: .whitespacesAndNewlines) }
        return (trim(parts[0]), true, trim(parts.dropFirst().joined()))
    }

    public func label(handler: String, stepId: String, field: String) -> String {
        text(handler, "step.\(stepId).data.\(field)") ?? field
    }

    public func error(handler: String, code: String) -> String {
        text(handler, "error.\(code)") ?? code
    }

    public func abortReason(handler: String, reason: String) -> String? {
        text(handler, "abort.\(reason)")
    }

    /// The placeholder the server fills with the QR code as an image, and the one that holds what
    /// the code says.
    public static let qrCodePlaceholder = "qr_code"
    public static let urlPlaceholder = "url"
}
