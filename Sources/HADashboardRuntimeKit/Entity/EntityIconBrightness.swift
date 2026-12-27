import Foundation
import HAKit

/// How much of its colour an entity's icon keeps for how bright the entity is: the frontend's
/// `stateColorBrightness`, which dims the icon of a light that is dimmed.
public enum EntityIconBrightness {
    /// The factor the icon's colour is multiplied by: 1 for an entity that is fully bright or has
    /// no brightness, and never less than about a half.
    public static func factor(of entity: HAEntity?) -> Double {
        // A plant's brightness is how much light falls on it.
        guard let entity, entity.domain != "plant",
              let brightness = (entity.attributes.dictionary["brightness"] as? NSNumber)?.doubleValue,
              brightness > 0 else {
            return 1
        }
        return min((brightness + 245) / 500, 1)
    }
}
