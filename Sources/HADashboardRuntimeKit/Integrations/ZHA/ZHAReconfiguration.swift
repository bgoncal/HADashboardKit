import Foundation

/// A device being configured again, as the reconfigure dialog follows it over
/// `zha/devices/reconfigure`: what each cluster answered to its binding and to the reporting of
/// its attributes, and how it ended.
public struct ZHAReconfiguration: Equatable, Sendable {
    public enum Status: String, Sendable {
        case started
        case failed
        case finished
    }

    /// The step the device went through (`_stages`).
    public enum Stage: String, Sendable {
        case binding
        case reporting
    }

    /// How the reporting of one attribute was configured (`AttributeConfigurationStatus`).
    public struct Attribute: Equatable, Sendable, Identifiable {
        public var id: Int
        public var name: String
        public var status: String
        public var min: Double?
        public var max: Double?
        public var change: Double?

        public var isSuccess: Bool {
            status == "SUCCESS"
        }
    }

    /// What one cluster answered (`ClusterConfigurationStatus`).
    public struct ClusterStatus: Equatable, Sendable, Identifiable {
        public var cluster: ZHACluster
        /// Whether the binding succeeded; `nil` until the device says.
        public var bindSuccess: Bool?
        public var attributes: [Attribute] = []

        public var id: String { cluster.id }
    }

    public private(set) var status: Status?
    public private(set) var stages: [Stage] = []
    /// The clusters in the order the server listed them.
    public private(set) var clusters: [ClusterStatus] = []
    private var allSuccessful = true

    public init() {}

    /// The reconfiguration starts: the device's clusters, none of which has answered yet.
    public mutating func start(clusters: [ZHACluster]) {
        self.clusters = clusters.map { ClusterStatus(cluster: $0) }
        stages = []
        allSuccessful = true
        status = .started
    }

    /// Takes a message of the subscription. `true` once the device is done
    /// (`zha_channel_cfg_done`), which is when the subscription is closed.
    ///
    /// As the frontend, a message is matched to a cluster by the cluster's id alone, and only a
    /// binding that failed makes the reconfiguration a failed one: the frontend's check of the
    /// attributes' statuses never finds a failure (it tests `status in [...]`, which looks at the
    /// list's indexes).
    @discardableResult
    public mutating func handle(_ message: HADashboardValue) -> Bool {
        let type = message["type"]?.stringValue
        if type == "zha_channel_cfg_done" {
            status = allSuccessful ? .finished : .failed
            return true
        }
        let data = message["zha_channel_msg_data"]
        guard let index = clusters.firstIndex(where: { $0.cluster.clusterId == data?["cluster_id"]?.intValue }) else {
            return false
        }
        if type == "zha_channel_bind" {
            if stages.isEmpty {
                stages = [.binding]
            }
            let success = data?["success"]?.boolValue ?? false
            clusters[index].bindSuccess = success
            allSuccessful = allSuccessful && success
        }
        if type == "zha_channel_configure_reporting" {
            if !stages.isEmpty, !stages.contains(.reporting) {
                stages.append(.reporting)
            }
            // The server sends the attributes as a list, or by name.
            let attributes = data?["attributes"]?.arrayValue
                ?? data?["attributes"]?.objectValue.map { $0.sorted { $0.key < $1.key }.map(\.value) } ?? []
            for attribute in attributes {
                guard let id = attribute["id"]?.intValue else {
                    continue
                }
                let read = Attribute(
                    id: id,
                    name: attribute["name"]?.stringValue ?? "",
                    status: attribute["status"]?.stringValue ?? "",
                    min: attribute["min"]?.doubleValue,
                    max: attribute["max"]?.doubleValue,
                    change: attribute["change"]?.doubleValue
                )
                if let known = clusters[index].attributes.firstIndex(where: { $0.id == id }) {
                    clusters[index].attributes[known] = read
                } else {
                    clusters[index].attributes.append(read)
                }
            }
        }
        return false
    }
}
