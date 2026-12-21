import Foundation

/// What an integration's card says under its name (`computeIntegrationCardSummary`): how many
/// devices, services, entities or entries it has, and how many entries need attention.
public struct IntegrationCardSummary: Equatable, Sendable {
    public let unit: IntegrationCardSummaryUnit
    public let count: Int
    /// The entries that need attention, counted in entries.
    public let attention: Int
    /// The state the entries that need attention share; `nil` when they differ.
    public let attentionState: ConfigEntryState?

    public init(
        unit: IntegrationCardSummaryUnit,
        count: Int,
        attention: Int = 0,
        attentionState: ConfigEntryState? = nil
    ) {
        self.unit = unit
        self.count = count
        self.attention = attention
        self.attentionState = attentionState
    }

    /// `ATTENTION_STATES`: an entry in one of them needs the user.
    static let attentionStates: [ConfigEntryState] = [
        .migrationError, .setupError, .setupRetry, .failedUnload, .notLoaded,
    ]

    /// `CARD_STATE_PRIORITY`: the state a card shows is the first of these any of its entries is in.
    static let statePriority: [ConfigEntryState] = attentionStates + [.setupInProgress, .unloadInProgress]

    /// `computeIntegrationCardState`.
    public static func state(of entries: [ConfigEntry]) -> ConfigEntryState {
        statePriority.first { state in entries.contains { $0.state == state } } ?? .loaded
    }

    /// `computeIntegrationCardSummary`: `nil` when there is nothing to count.
    public init?(entries: [ConfigEntry], devices: [ConfigDevice], entityCount: Int) {
        let attentionEntries = entries.filter { Self.attentionStates.contains($0.state) }
        let uiEntries = entries.filter { $0.source != "yaml" }
        if !attentionEntries.isEmpty {
            let states = Set(attentionEntries.map(\.state))
            self.init(
                unit: .entries,
                count: max(uiEntries.count, attentionEntries.count),
                attention: attentionEntries.count,
                attentionState: states.count == 1 ? states.first : nil
            )
        } else if !devices.isEmpty {
            self.init(unit: devices.allSatisfy(\.isService) ? .services : .devices, count: devices.count)
        } else if entityCount > 0 {
            self.init(unit: .entities, count: entityCount)
        } else if !uiEntries.isEmpty {
            self.init(unit: .entries, count: uiEntries.count)
        } else {
            return nil
        }
    }
}
