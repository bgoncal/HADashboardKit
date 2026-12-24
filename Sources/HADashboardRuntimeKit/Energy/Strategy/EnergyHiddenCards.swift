import Foundation

/// The cards hidden from the energy dashboard, for everyone (`hidden_cards` of the frontend's
/// system data `energy`). A key this package does not know is kept.
public struct EnergyHiddenCards: Equatable, Sendable {
    public private(set) var keys: [String]

    public init(keys: [String] = []) {
        self.keys = keys
    }

    /// Reads what is kept under `energy`.
    public init(systemData: HADashboardValue?) {
        self.init(keys: systemData?["hidden_cards"]?.arrayValue?.compactMap(\.stringValue) ?? [])
    }

    /// What is saved under `energy`: nothing at all when no card is hidden.
    public var systemData: HADashboardValue {
        keys.isEmpty ? .object([:]) : ["hidden_cards": .array(keys.map(HADashboardValue.string))]
    }

    public func hides(_ card: EnergyCardKey) -> Bool {
        keys.contains(card.rawValue)
    }

    public mutating func set(_ card: EnergyCardKey, isHidden: Bool) {
        keys.removeAll { $0 == card.rawValue }
        if isHidden {
            keys.append(card.rawValue)
        }
    }

    /// Whether the same cards are hidden, in whatever order.
    public func isSame(as other: EnergyHiddenCards) -> Bool {
        Set(keys) == Set(other.keys)
    }

    /// The views whose cards can be hidden, in the frontend's order (`VIEW_GROUPS`), with their
    /// cards. A view none of whose cards has anything to show is left out.
    public static func groups(
        for preferences: EnergyDashboardPreferences
    ) -> [(view: EnergyViewPath, cards: [EnergyCardKey])] {
        [EnergyViewPath.overview, .electricity, .gas, .water, .now].compactMap { view in
            let cards = EnergyCardKey.allCases.filter { $0.view == view }
            return cards.contains { $0.isApplicable(to: preferences) } ? (view, cards) : nil
        }
    }
}
