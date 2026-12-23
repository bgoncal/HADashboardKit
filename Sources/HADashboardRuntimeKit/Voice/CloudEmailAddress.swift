import Foundation

/// An address as the forms of Home Assistant Cloud take it: what a browser's e-mail field does with
/// what was typed.
public enum CloudEmailAddress {
    /// The address without the spaces around it, which a keyboard's suggestions leave.
    public static func trimmed(_ typed: String) -> String {
        typed.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// Whether it reads as an address: something, an `@`, something.
    public static func isValid(_ typed: String) -> Bool {
        let parts = trimmed(typed).split(separator: "@", omittingEmptySubsequences: false)
        return parts.count == 2 && parts.allSatisfy { !$0.isEmpty }
    }
}
