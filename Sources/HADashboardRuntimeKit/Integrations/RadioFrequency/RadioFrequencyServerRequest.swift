import Foundation

/// What the Radio frequency panel reads from the server or asks it to do, one case per call, with the
/// fields the frontend sends.
public enum RadioFrequencyServerRequest: IntegrationPanelRequest {
    public var message: IntegrationServerMessage {
        switch self {}
    }

    public var changesServer: Bool {
        switch self {}
    }

    public var isDestructive: Bool {
        switch self {}
    }
}
