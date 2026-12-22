import Foundation

/// What the Matter panel reads from the server or asks it to do, one case per call, with the
/// fields the frontend sends.
public enum MatterServerRequest: IntegrationPanelRequest {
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
