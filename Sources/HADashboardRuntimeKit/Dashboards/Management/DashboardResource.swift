import Foundation

/// A resource the dashboards load (`LovelaceResource`): a custom card's module, a stylesheet.
public struct DashboardResource: Identifiable, Equatable, Sendable {
    public var id: String
    public var type: DashboardResourceType
    public var url: String

    public init(id: String, type: DashboardResourceType, url: String) {
        self.id = id
        self.type = type
        self.url = url
    }

    public init?(value: HADashboardValue) {
        // The server's ids are text; YAML resources may come with none.
        guard let url = value["url"]?.stringValue else {
            return nil
        }
        self.init(
            id: value["id"]?.stringValue ?? url,
            type: DashboardResourceType(serverValue: value["type"]?.stringValue),
            url: url
        )
    }

    /// The resources as the page lists them: by address.
    public static func resources(_ value: HADashboardValue?) -> [DashboardResource] {
        (value?.arrayValue ?? []).compactMap(DashboardResource.init(value:))
            .sorted { $0.url.localizedStandardCompare($1.url) == .orderedAscending }
    }
}
