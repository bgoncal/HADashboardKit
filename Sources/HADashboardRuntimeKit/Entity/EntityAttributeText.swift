import Foundation
import HAKit

/// One attribute of an entity as a row of a card writes it, between the row's `prefix` and
/// `suffix`: what `hui-attribute-row` and the picture glance card show in place of a state.
public enum EntityAttributeText {
    /// `nil` when the entity has no such attribute.
    public static func text(
        _ attribute: String,
        of entity: HAEntity?,
        prefix: String? = nil,
        suffix: String? = nil
    ) -> String? {
        guard let value = entity?.attributes.dictionary[attribute], !(value is NSNull) else {
            return nil
        }
        let text = HADashboardValue(any: value).stringValue ?? String(describing: value)
        return (prefix ?? "") + text + (suffix ?? "")
    }
}
