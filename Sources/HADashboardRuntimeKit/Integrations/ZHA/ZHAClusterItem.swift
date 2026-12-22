import Foundation

/// An attribute or a command of a cluster (`Attribute`, `Command`): its name and id, and for a
/// command its type (`server`, `client`) and the form of its parameters.
public struct ZHAClusterItem: Equatable, Sendable, Identifiable {
    public var name: String
    public var id: Int
    /// A command's type; `nil` for an attribute.
    public var type: String?
    /// The form of a command's parameters, as the server sends it (`HaFormSchema[]`).
    public var schema: [HADashboardValue]

    public init(name: String, id: Int, type: String? = nil, schema: [HADashboardValue] = []) {
        self.name = name
        self.id = id
        self.type = type
        self.schema = schema
    }

    public init?(value: HADashboardValue) {
        guard let id = value["id"]?.intValue else {
            return nil
        }
        self.init(
            name: value["name"]?.stringValue ?? "",
            id: id,
            type: value["type"]?.stringValue,
            schema: value["schema"]?.arrayValue ?? []
        )
    }

    /// The items of an answer, by name as the frontend sorts them.
    public static func list(from value: HADashboardValue) -> [ZHAClusterItem] {
        (value.arrayValue ?? []).compactMap(ZHAClusterItem.init(value:))
            .sorted { $0.name.localizedCompare($1.name) == .orderedAscending }
    }

    /// How the frontend lists it: `name (id: 0x0000)`.
    public var label: String {
        "\(name) (id: \(ZHACluster.hex(id)))"
    }
}
