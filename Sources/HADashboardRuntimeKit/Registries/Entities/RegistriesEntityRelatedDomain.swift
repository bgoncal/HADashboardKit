import Foundation

/// What the delete question counts an entity's uses in (`RELATED_ENTITY_DOMAINS` of
/// `get-delete-confirmation-text.ts`), in the order it lists them.
public enum RegistriesEntityRelatedDomain: String, CaseIterable, Sendable {
    case automation
    case script
    case group
    case scene
    case unknown

    /// The four the question lists.
    public static let listed: [RegistriesEntityRelatedDomain] = [.automation, .script, .group, .scene]
}
