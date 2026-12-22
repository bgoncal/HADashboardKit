import Foundation

/// An item of the energy configuration: a source, a device or a fixed cost, where it is kept and
/// as it is written.
public struct EnergyConfigItem: Identifiable, Equatable, Sendable {
    public let group: EnergyConfigGroup
    /// Its place in its list, which is also where what is wrong with it is told.
    public let index: Int
    public let value: [String: HADashboardValue]

    public init(group: EnergyConfigGroup, index: Int, value: [String: HADashboardValue]) {
        self.group = group
        self.index = index
        self.value = value
    }

    /// What its editor's address finds it by.
    public var key: String {
        group.key(of: value)
    }

    public var id: String {
        "\(group.section.rawValue)/\(index)"
    }

    /// The name the user gave it, when they gave one.
    public var name: String? {
        value["name"]?.stringValue.flatMap { $0.isEmpty ? nil : $0 }
    }

    /// The statistic it is named after when it has no name: a fixed cost has none.
    public var labelStatistic: String? {
        group.kind == .fixedCost ? nil : (key.isEmpty ? nil : key)
    }

    public var route: EnergyConfigRoute {
        group.route(key: key)
    }
}
