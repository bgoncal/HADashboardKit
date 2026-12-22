import Foundation

/// How a text helper is shown: `mode` of `InputText`.
public enum RegistriesHelperTextMode: String, CaseIterable, Sendable {
    case text
    case password
    case unknown
}
