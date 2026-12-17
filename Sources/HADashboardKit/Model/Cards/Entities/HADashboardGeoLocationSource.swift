import Foundation

/// A source of `geo_location` entities whose members a map shows (`all` for every source).
/// `GeoLocationSourceConfig` in the frontend.
public struct HADashboardGeoLocationSource: Equatable, Sendable {
    public let source: String
    public let labelMode: HADashboardMapLabelMode?
    public let attribute: String?
    public let unit: String?
    public let isInFocus: Bool?

    public init?(value: HADashboardValue) {
        let value: HADashboardValue = value.stringValue.map { ["source": .string($0)] } ?? value
        guard let source = value["source"]?.stringValue else {
            return nil
        }
        self.source = source
        self.labelMode = value.word("label_mode", unknown: .unknown)
        self.attribute = value["attribute"]?.stringValue
        self.unit = value["unit"]?.stringValue
        self.isInFocus = value["focus"]?.boolValue
    }

    /// Reads a list whose entries are each a mapping or the bare id of an entity.
    static func list(from value: HADashboardValue?) -> [HADashboardGeoLocationSource] {
        (value?.arrayValue ?? []).compactMap(HADashboardGeoLocationSource.init(value:))
    }
}
