import Foundation

/// A storage the Supervisor mounted beside the data disk (`SupervisorMount` of `GET /mounts`): a
/// network share or a local disk, what it is used for and whether it is up.
public struct SupervisorMount: Equatable, Identifiable, Sendable {
    public var name: String
    public var type: SupervisorMountType
    public var usage: SupervisorMountUsage?
    public var state: SupervisorMountState?
    public var isReadOnly: Bool
    public var server: String?
    public var port: Int?
    public var path: String?
    public var share: String?
    public var uuid: String?
    public var filesystem: String?

    public var id: String { name }

    public init(
        name: String,
        type: SupervisorMountType,
        usage: SupervisorMountUsage? = nil,
        state: SupervisorMountState? = nil,
        isReadOnly: Bool = false,
        server: String? = nil,
        port: Int? = nil,
        path: String? = nil,
        share: String? = nil,
        uuid: String? = nil,
        filesystem: String? = nil
    ) {
        self.name = name
        self.type = type
        self.usage = usage
        self.state = state
        self.isReadOnly = isReadOnly
        self.server = server
        self.port = port
        self.path = path
        self.share = share
        self.uuid = uuid
        self.filesystem = filesystem
    }

    /// `nil` without a name.
    public init?(value: HADashboardValue) {
        guard let name = value["name"]?.stringValue else {
            return nil
        }
        self.init(
            name: name,
            type: value.machineWord("type", unknown: SupervisorMountType.unknown) ?? .unknown,
            usage: value.machineWord("usage", unknown: SupervisorMountUsage.unknown),
            state: value.machineWord("state", unknown: SupervisorMountState.unknown),
            isReadOnly: value["read_only"]?.boolValue ?? false,
            server: value["server"]?.stringValue,
            port: value["port"]?.intValue,
            path: value["path"]?.stringValue,
            share: value["share"]?.stringValue,
            uuid: value["uuid"]?.stringValue,
            filesystem: value["filesystem"]?.stringValue
        )
    }

    /// The mounts of a `GET /mounts` answer.
    public static func list(value: HADashboardValue) -> [SupervisorMount] {
        (value["mounts"]?.arrayValue ?? []).compactMap(SupervisorMount.init(value:))
    }

    /// `supervisorMountDescription`: a disk by its file system and id, a share by where it is.
    public var summary: String {
        if type == .disk {
            return [filesystem, uuid].compactMap { $0 }.filter { !$0.isEmpty }.joined(separator: " • ")
        }
        let host = "\(server ?? "")\(port.map { ":\($0)" } ?? "")"
        return type == .nfs ? "\(host)\(path ?? "")" : "\(host):\(share ?? "")"
    }
}
