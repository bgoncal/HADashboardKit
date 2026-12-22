import Foundation

/// A My link that leads nowhere on this server, and what the frontend would say and do about it.
public struct MyLinkFailure: Equatable, Sendable {
    public let kind: MyLinkErrorKind
    /// The integration that is not loaded, for `noComponent` and `noSupervisor`.
    public let component: String?
    /// For a link that needs Zigbee, Z-Wave or Matter on a server without it, the frontend offers
    /// to set it up (`protocolIntegrationPicked`), with the device's integration and brand when
    /// the link names them.
    public let protocolSetup: MyLinkProtocolSetup?

    public init(kind: MyLinkErrorKind, component: String? = nil, protocolSetup: MyLinkProtocolSetup? = nil) {
        self.kind = kind
        self.component = component
        self.protocolSetup = protocolSetup
    }
}
