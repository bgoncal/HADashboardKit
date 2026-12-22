import Foundation

/// The rules of the network health page (`network-health.ts`): how good each device's link is,
/// how many devices are in each band, and which devices need attention or are worth a look.
public struct ZHANetworkHealth: Equatable, Sendable {
    /// Link quality below which a device sits at the edge of its radio range (`WEAK_LQI`).
    public static let weakLQI = 30.0
    /// Link quality from which a device is comfortably connected (`STRONG_LQI`).
    public static let strongLQI = 60.0
    /// Battery percentage at or below which a device is running low (`LOW_BATTERY`).
    public static let lowBattery = 20.0

    /// The devices the page reports on: every device but the coordinator (`managedDevices`).
    public let devices: [ZHADevice]
    /// The link quality the neighbour tables report for each device, by IEEE address.
    public let links: [String: Double]
    /// The router each end device is a child of, by the device's IEEE address (`parentByIeee`).
    public let parents: [String: String]

    public init(devices all: [ZHADevice]) {
        self.devices = all.filter { !$0.isActiveCoordinator }
        self.links = Self.neighborLinkQualities(all)
        self.parents = Self.parents(all)
    }

    /// `neighborLinkQualities`: an end device takes the entry of the router it is a child of; any
    /// other device the best entry a neighbour reports. Unavailable routers' tables are skipped.
    static func neighborLinkQualities(_ devices: [ZHADevice]) -> [String: Double] {
        let endDevices = Set(devices.filter { $0.deviceType == .endDevice }.map(\.ieee))
        var best: [String: Double] = [:]
        var parent: [String: Double] = [:]
        for router in devices where router.isAvailable {
            for neighbor in router.neighbors {
                guard let lqi = neighbor.linkQuality else {
                    continue
                }
                if endDevices.contains(neighbor.ieee) {
                    if neighbor.isChild {
                        parent[neighbor.ieee] = lqi
                    }
                    continue
                }
                best[neighbor.ieee] = max(best[neighbor.ieee] ?? -1, lqi)
            }
        }
        return best.merging(parent) { _, parent in parent }
    }

    static func parents(_ devices: [ZHADevice]) -> [String: String] {
        let endDevices = Set(devices.filter { $0.deviceType == .endDevice }.map(\.ieee))
        var parents: [String: String] = [:]
        for device in devices where device.isAvailable {
            for neighbor in device.neighbors where neighbor.isChild && endDevices.contains(neighbor.ieee) {
                parents[neighbor.ieee] = device.displayName
            }
        }
        return parents
    }

    /// `linkQuality`: from the neighbour tables when they list the device, else its last packet.
    public func linkQuality(of device: ZHADevice) -> Double? {
        links[device.ieee] ?? device.lqi
    }

    /// `signalBand`, with an offline device in the band of its own as the bar counts it.
    public func band(of device: ZHADevice) -> ZHASignalBand {
        guard device.isAvailable else {
            return .offline
        }
        guard let lqi = linkQuality(of: device) else {
            return .unknown
        }
        if lqi < Self.weakLQI {
            return .weak
        }
        return lqi < Self.strongLQI ? .fair : .strong
    }

    /// `countBands`.
    public var bandCounts: [ZHASignalBand: Int] {
        Dictionary(grouping: devices, by: band(of:)).mapValues(\.count)
    }

    /// `powerSource`: `Mains` is mains; `Battery or Unknown` is shown as battery.
    public static func isBatteryPowered(_ device: ZHADevice) -> Bool? {
        if device.powerSource == "Mains" {
            return false
        }
        return device.powerSource?.hasPrefix("Battery") == true ? true : nil
    }

    /// `findings`: the devices each finding lists. A disabled device is not reported on; an
    /// offline one is only listed as offline.
    ///
    /// - Parameters:
    ///   - batteryLevel: a device's battery percentage, `nil` when it has no battery sensor.
    ///   - isDisabled: whether a device is disabled in the device registry.
    ///   - hasRegisteredEntities: whether the entity registry holds any entity of a device.
    public func findings(
        batteryLevel: (ZHADevice) -> Double?,
        isDisabled: (ZHADevice) -> Bool,
        hasRegisteredEntities: (ZHADevice) -> Bool
    ) -> [ZHAHealthFinding: [ZHADevice]] {
        let active = devices.filter { !isDisabled($0) }
        let online = active.filter(\.isAvailable)
        return [
            .offline: active.filter { !$0.isAvailable },
            .setupUnfinished: active.filter { $0.entities.isEmpty && !hasRegisteredEntities($0) },
            .weakSignal: online.filter { band(of: $0) == .weak }
                .sorted { (linkQuality(of: $0) ?? 0) < (linkQuality(of: $1) ?? 0) },
            .lowBattery: online.filter { batteryLevel($0).map { $0 <= Self.lowBattery } ?? false }
                .sorted { (batteryLevel($0) ?? 0) < (batteryLevel($1) ?? 0) },
        ]
    }

    /// `attentionCount`: how many devices need attention; one that is both offline and not set up
    /// counts once.
    public static func attentionCount(_ findings: [ZHAHealthFinding: [ZHADevice]]) -> Int {
        Set(ZHAHealthFinding.needsAttention.flatMap { findings[$0] ?? [] }.map(\.ieee)).count
    }
}
