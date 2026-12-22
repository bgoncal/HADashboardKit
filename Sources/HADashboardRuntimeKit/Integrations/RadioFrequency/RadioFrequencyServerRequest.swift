import Foundation

/// What the radio frequency panel reads from the server (`src/data/radio_frequency.ts`).
public enum RadioFrequencyServerRequest: IntegrationPanelRequest {
    /// `radio_frequency/list`: the transmitter and receiver entities, with the frequencies and
    /// modulations each supports.
    case list

    public var message: IntegrationServerMessage {
        switch self {
        case .list: .command(type: "radio_frequency/list", data: [:])
        }
    }

    public var changesServer: Bool {
        false
    }

    public var isDestructive: Bool {
        false
    }
}
