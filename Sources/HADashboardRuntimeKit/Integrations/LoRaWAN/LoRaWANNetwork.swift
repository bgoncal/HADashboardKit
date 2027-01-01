import Foundation

/// The LoRaWAN connections and the devices heard over them, as the server sends them
/// (`LoRaWANDevices`).
public struct LoRaWANNetwork: Equatable, Sendable {
    public var devices: [LoRaWANDevice]
    public var connections: [LoRaWANConnection]

    public init(devices: [LoRaWANDevice] = [], connections: [LoRaWANConnection] = []) {
        self.devices = devices
        self.connections = connections
    }

    public init(value: HADashboardValue) {
        self.init(
            devices: (value["devices"]?.arrayValue ?? []).compactMap(LoRaWANDevice.init(value:)),
            connections: (value["connections"]?.arrayValue ?? []).compactMap(LoRaWANConnection.init(value:))
        )
    }

    /// The devices of a connection; of all of them for `nil`.
    public func devices(of connection: String?) -> [LoRaWANDevice] {
        connection.map { id in devices.filter { $0.connection.id == id } } ?? devices
    }

    /// `connectionLabels`: what each connection is called by its id. Connections with the same
    /// title are numbered in the order of their ids, past the numbers another title already has.
    public var connectionLabels: [String: String] {
        var titles: [String] = []
        var byTitle: [String: [LoRaWANConnection]] = [:]
        for connection in connections {
            if byTitle[connection.title] == nil {
                titles.append(connection.title)
            }
            byTitle[connection.title, default: []].append(connection)
        }
        var used = Set(titles)
        var labels: [String: String] = [:]
        for title in titles {
            let matching = byTitle[title] ?? []
            guard matching.count > 1 else {
                matching.forEach { labels[$0.id] = title }
                continue
            }
            var number = 1
            for connection in matching.sorted(by: { $0.id < $1.id }) {
                while used.contains("\(title) (\(number))") {
                    number += 1
                }
                let label = "\(title) (\(number))"
                used.insert(label)
                labels[connection.id] = label
                number += 1
            }
        }
        return labels
    }
}
