import Foundation

/// What a server's version lets the energy configuration keep. A list a server does not know is
/// refused when it is saved, so what came later is offered only from the release that has it.
public struct EnergyConfigFeatures: Equatable, Sendable {
    /// Heat (sources and devices) and fixed costs, which came with Home Assistant 2027.1.
    public var heatAndFixedCosts: Bool

    public init(heatAndFixedCosts: Bool) {
        self.heatAndFixedCosts = heatAndFixedCosts
    }

    /// - Parameter serverVersion: The `version` of `get_config`. Without one, only what every
    ///   server has is offered.
    public init(serverVersion: String?) {
        self.init(heatAndFixedCosts: serverVersion.map {
            HomeNewOverviewNotice.isAtLeast($0, major: 2027, minor: 1)
        } ?? false)
    }

    /// The tabs the page offers, in the frontend's order.
    public var tabs: [EnergyConfigTab] {
        EnergyConfigTab.allCases.filter { tab in
            switch tab {
            case .electricity, .gas, .water: true
            case .heat: heatAndFixedCosts
            case .unknown: false
            }
        }
    }
}
