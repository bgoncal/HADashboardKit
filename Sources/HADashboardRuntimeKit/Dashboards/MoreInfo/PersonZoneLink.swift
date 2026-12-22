import Foundation

/// "Create zone" on a person's details (`more-info-person`'s `showZoneEditor`): the frontend opens
/// the new zone's editor on where the person is. It hands the coordinates over in memory; here they
/// go in the address, for the page that draws `/config/zone/new` to read.
public enum PersonZoneLink {
    public static let newZonePath = "/config/zone/new"

    /// The address of the new zone's editor, with the person's coordinates when they have any.
    public static func newZoneAddress(latitude: Double?, longitude: Double?) -> String {
        guard let latitude, let longitude else {
            return newZonePath
        }
        return "\(newZonePath)?latitude=\(latitude)&longitude=\(longitude)"
    }

    /// The same, from a person's attributes as the server sends them.
    public static func newZoneAddress(of attributes: [String: Any]) -> String {
        newZoneAddress(
            latitude: (attributes["latitude"] as? NSNumber)?.doubleValue,
            longitude: (attributes["longitude"] as? NSNumber)?.doubleValue
        )
    }
}
