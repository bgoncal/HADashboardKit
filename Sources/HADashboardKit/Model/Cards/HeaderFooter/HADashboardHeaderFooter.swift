import Foundation

/// What an entities card shows over its rows or under them: the frontend's
/// `LovelaceHeaderFooterConfig`.
public enum HADashboardHeaderFooter: Equatable, Sendable {
    case picture(HADashboardPictureHeaderFooter)
    /// Entities drawn as buttons, side by side.
    case buttons([HADashboardEntityRow])
    case graph(HADashboardGraphHeaderFooter)
    /// A custom header or footer, or one newer than this version of the package, by its `type`.
    case unknown(String)

    init?(value: HADashboardValue?) {
        guard let value, let type = value["type"]?.stringValue else {
            return nil
        }
        switch type {
        case "picture":
            self = HADashboardPictureHeaderFooter(value: value).map(HADashboardHeaderFooter.picture) ?? .unknown(type)
        case "buttons":
            self = .buttons((value["entities"]?.arrayValue ?? []).enumerated().compactMap { index, entity in
                HADashboardEntityRow(value: entity, index: index)
            })
        case "graph":
            self = HADashboardGraphHeaderFooter(value: value).map(HADashboardHeaderFooter.graph) ?? .unknown(type)
        default:
            self = .unknown(type)
        }
    }
}
