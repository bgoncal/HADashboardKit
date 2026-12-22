import Foundation

/// A device SmartStart waits for, or included through it (`ZwaveJSProvisioningEntry`).
public struct ZWaveJSProvisioningEntry: Equatable, Identifiable, Sendable {
    /// The device specific key, `aaaaa-bbbbb-ccccc-ddddd-eeeee-fffff-11111-22222`.
    public var dsk: String
    public var securityClasses: [ZWaveJSSecurityClass]
    /// The node the device became once it was included.
    public var nodeId: Int?
    public var status: ZWaveJSProvisioningEntryStatus
    /// The device the registry keeps for the entry (`device_id`, among the entry's other
    /// properties).
    public var deviceId: String?

    public var id: String { dsk }

    public init(
        dsk: String,
        securityClasses: [ZWaveJSSecurityClass] = [],
        nodeId: Int? = nil,
        status: ZWaveJSProvisioningEntryStatus = .active,
        deviceId: String? = nil
    ) {
        self.dsk = dsk
        self.securityClasses = securityClasses
        self.nodeId = nodeId
        self.status = status
        self.deviceId = deviceId
    }

    public init?(value: HADashboardValue) {
        guard let dsk = value["dsk"]?.stringValue else {
            return nil
        }
        self.init(
            dsk: dsk,
            securityClasses: (value["securityClasses"]?.arrayValue ?? []).map { ZWaveJSSecurityClass(value: $0) },
            nodeId: value["nodeId"]?.intValue,
            status: ZWaveJSProvisioningEntryStatus(value: value["status"]),
            deviceId: value["device_id"]?.stringValue
        )
    }

    public static func list(from value: HADashboardValue) -> [ZWaveJSProvisioningEntry] {
        (value.arrayValue ?? []).compactMap(ZWaveJSProvisioningEntry.init(value:))
    }

    /// How many of the entries are devices still waited for: not included, and active. What the
    /// dashboard counts as "not included".
    public static func waitingCount(in entries: [ZWaveJSProvisioningEntry]) -> Int {
        entries.filter { $0.nodeId == nil && $0.status == .active }.count
    }
}
