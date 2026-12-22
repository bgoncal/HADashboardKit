import Foundation
import HAIconicKit

/// A page the connectivity list of the settings leads to: the frontend's
/// `configSections.connectivity` (`panels/config/config-sections.ts`), in its order.
public enum ConnectivityPage: String, CaseIterable, Sendable {
    case matter
    case zha
    case zwaveJS = "zwave_js"
    case knx
    case lorawan
    case mqtt
    case thread
    case bluetooth
    case serial
    case modbus
    case infrared
    case radioFrequency = "radio_frequency"
    case insteon
    case tags

    /// The page's address on the server.
    public var path: String {
        switch self {
        case .matter: "/config/matter"
        case .zha: "/config/zha"
        case .zwaveJS: "/config/zwave_js"
        case .knx: "/knx"
        case .lorawan: "/config/lorawan"
        case .mqtt: "/config/mqtt"
        case .thread: "/config/thread"
        case .bluetooth: "/config/bluetooth"
        case .serial: "/config/serial"
        case .modbus: "/config/modbus"
        case .infrared: "/config/infrared"
        case .radioFrequency: "/config/radio-frequency"
        case .insteon: "/insteon"
        case .tags: "/config/tags"
        }
    }

    /// The page's icon where the frontend draws one of Material Design's. `nil` where it draws
    /// the protocol's own mark (Matter, KNX, LoRaWAN, MQTT, Thread, Insteon), which is the
    /// integration's brand icon (``brandDomain``).
    public var icon: MaterialDesignIcons? {
        switch self {
        case .zha: .zigbeeIcon
        case .zwaveJS: .zWaveIcon
        case .bluetooth: .bluetoothIcon
        case .serial: .cableDataIcon
        case .modbus: .transitConnectionVariantIcon
        case .infrared: .remoteIcon
        case .radioFrequency: .radioTowerIcon
        case .tags: .nfcVariantIcon
        case .matter, .knx, .lorawan, .mqtt, .thread, .insteon: nil
        }
    }

    /// The integration whose brand icon stands for the page.
    public var brandDomain: String {
        switch self {
        case .serial: "usb"
        case .tags: "tag"
        default: rawValue
        }
    }

    /// The colour of the disc the page's icon sits on, as the frontend writes it.
    public var iconColorHex: String {
        switch self {
        case .matter: "#2458B3"
        case .zha: "#E74011"
        case .zwaveJS: "#153163"
        case .knx: "#4EAA66"
        case .lorawan: "#009fe3"
        case .mqtt: "#660066"
        case .thread: "#ED7744"
        case .bluetooth: "#0082FC"
        case .serial: "#607D8B"
        case .modbus: "#00897B"
        case .infrared: "#9C27B0"
        case .radioFrequency: "#E74011"
        case .insteon: "#E4002C"
        case .tags: "#616161"
        }
    }

    /// The integration that has to be loaded for the page to be listed. `nil` for a page that
    /// needs none (infrared, which is listed by its entities).
    public var component: String? {
        switch self {
        case .matter: "matter"
        case .zha: "zha"
        case .zwaveJS: "zwave_js"
        case .knx: "knx"
        case .lorawan: "lorawan"
        case .mqtt: "mqtt"
        case .thread: "thread"
        case .bluetooth: "bluetooth"
        case .serial: "usb"
        case .modbus: "modbus"
        case .infrared: nil
        case .radioFrequency: "radio_frequency"
        case .insteon: "insteon"
        case .tags: "tag"
        }
    }

    /// The domain one entity of which has to exist for the page to be listed (the frontend's
    /// `getHasDomainCheck`). `nil` for a page that asks for none.
    public var entityDomain: String? {
        switch self {
        case .infrared: "infrared"
        case .radioFrequency: "radio_frequency"
        default: nil
        }
    }

    /// Whether the page is listed, as `filterNavigationPages` decides: every page is an
    /// administrator's; Bluetooth is listed only when it has config entries, whatever is loaded;
    /// the others when their integration is loaded and, for those that ask, an entity of their
    /// domain exists.
    public func isListed(
        components loaded: Set<String>,
        entityIds: some Sequence<String>,
        isAdmin: Bool,
        hasBluetoothConfigEntries: Bool
    ) -> Bool {
        guard isAdmin else {
            return false
        }
        if self == .bluetooth {
            return hasBluetoothConfigEntries
        }
        if let component, !loaded.contains(component) {
            return false
        }
        if let entityDomain {
            let prefix = "\(entityDomain)."
            return entityIds.contains { $0.hasPrefix(prefix) }
        }
        return true
    }

    /// The pages listed for a server, in the frontend's order.
    public static func listed(
        components: Set<String>,
        entityIds: some Sequence<String>,
        isAdmin: Bool,
        hasBluetoothConfigEntries: Bool
    ) -> [ConnectivityPage] {
        let ids = Array(entityIds)
        return allCases.filter {
            $0.isListed(
                components: components,
                entityIds: ids,
                isAdmin: isAdmin,
                hasBluetoothConfigEntries: hasBluetoothConfigEntries
            )
        }
    }
}
