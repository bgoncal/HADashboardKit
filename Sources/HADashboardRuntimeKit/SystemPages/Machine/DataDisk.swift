import Foundation

/// A disk the data can be moved to (`Datadisk` of `GET /os/datadisk/list`).
public struct DataDisk: Equatable, Identifiable, Sendable {
    public var id: String
    public var name: String
    public var vendor: String
    public var model: String
    public var serial: String
    public var size: Double

    public init(
        id: String,
        name: String,
        vendor: String = "",
        model: String = "",
        serial: String = "",
        size: Double = 0
    ) {
        self.id = id
        self.name = name
        self.vendor = vendor
        self.model = model
        self.serial = serial
        self.size = size
    }

    /// The disks of the answer; none when it lists no device (`data.devices.length > 0`).
    public static func list(value: HADashboardValue) -> [DataDisk] {
        guard value["devices"]?.arrayValue?.isEmpty == false else {
            return []
        }
        return (value["disks"]?.arrayValue ?? []).compactMap { disk in
            guard let id = disk["id"]?.stringValue else {
                return nil
            }
            return DataDisk(
                id: id,
                name: disk["name"]?.stringValue ?? id,
                vendor: disk["vendor"]?.stringValue ?? "",
                model: disk["model"]?.stringValue ?? "",
                serial: disk["serial"]?.stringValue ?? "",
                size: disk["size"]?.doubleValue ?? 0
            )
        }
    }

    /// `calculateMoveTime`: the minutes a move is said to take, from the host's disk use (GB) and
    /// how long it takes to start, at 30 MB/s, rounded up to ten.
    public static func moveMinutes(diskUsedGB: Double, startupSeconds: Double?) -> Int {
        let moveTime = diskUsedGB * 1000 / 60 / 30
        let rebootTime = (startupSeconds ?? 0) * 4 / 60
        return Int(((moveTime + rebootTime) / 10).rounded(.up)) * 10
    }
}
