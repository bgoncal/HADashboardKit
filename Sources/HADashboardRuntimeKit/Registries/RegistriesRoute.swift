import Foundation

/// The frontend's addresses the registries' slice draws a page for, with what each carries in its
/// path and in the query the frontend's page reads.
public enum RegistriesRoute: Hashable, Sendable {
    /// `/config/areas`, `/config/areas/dashboard`.
    case areas
    /// `/config/areas/area/<area id>`.
    case area(areaId: String)
    /// `/config/labels`.
    case labels
    /// `/config/category/<scope>`: the categories of the automations, scenes, scripts or helpers.
    /// The frontend edits them from each list's filter; the address is this package's own.
    case categories(scope: ConfigCategoryScope)
    /// `/config/tags`.
    case tags
    /// `/config/person`.
    case people
    /// `/config/person/edit/<person id>`: the people page with a person's editor open, as the
    /// entity details' "Edit" of a person asks.
    case person(personId: String)
    /// `/config/zone`.
    case zones
    /// `/config/zone/new`: the zones page with a new zone's editor open.
    case newZone
    /// `/config/zone/new?latitude=<degrees>&longitude=<degrees>`: the same, the new zone starting
    /// at that place, as "Create zone" of a person's details asks.
    case newZoneAt(latitude: Double, longitude: Double)
    /// `/config/zone/edit/<zone's entity id>`: the zones page with a zone's editor open.
    case zone(entityId: String)
    /// `/config/users`.
    case users
    /// `/config/devices/device/<device id>`.
    case device(deviceId: String)
    /// `/config/integrations/integration/<domain>`.
    case integration(domain: String)
    /// `/config/integrations/dashboard/add`, with `?domain=` or `?brand=` when one is asked for.
    case addIntegration(domain: String?, brand: String?)
    /// `/config/application_credentials`.
    case applicationCredentials
    /// `/config/helpers/add`, with `?domain=` when a kind of helper is asked for.
    case addHelper(domain: String?)
    /// `/config/entities/entity/<entity id>`: an entity's settings. The frontend opens them over
    /// the entity's details; the address is this package's own.
    case entitySettings(entityId: String)
    /// `/config/entities/entity/<entity id>/labels`: an entity's labels alone, as the entity
    /// details' settings open them. The address is this package's own.
    case entityLabels(entityId: String)
    /// `/config/entities/entity/<entity id>/voice`: what an entity is to the voice assistants, as
    /// the entity details' settings open it. The address is this package's own.
    case entityVoice(entityId: String)

    /// Reads an address of the frontend, with or without its query: `nil` when it is not one of
    /// this slice's.
    public init?(address: String) {
        let components = URLComponents(string: address)
        let path = (components?.path ?? address)
            .split(separator: "/")
            .map { $0.removingPercentEncoding ?? String($0) }
        var query: [String: String] = [:]
        for item in components?.queryItems ?? [] {
            query[item.name] = item.value
        }
        guard path.first == "config", path.count >= 2 else {
            return nil
        }
        let rest = Array(path.dropFirst(2))
        switch (path[1], rest.count) {
        case ("areas", 0): self = .areas
        case ("areas", 1) where rest[0] == "dashboard": self = .areas
        case ("areas", 2) where rest[0] == "area": self = .area(areaId: rest[1])
        case ("labels", 0): self = .labels
        case ("category", 1):
            guard let scope = ConfigCategoryScope(rawValue: rest[0]) else {
                return nil
            }
            self = .categories(scope: scope)
        case ("tags", 0): self = .tags
        case ("person", 0): self = .people
        case ("person", 2) where rest[0] == "edit": self = .person(personId: rest[1])
        case ("zone", 0): self = .zones
        case ("zone", 1) where rest[0] == "new":
            if let latitude = query["latitude"].flatMap(Double.init),
               let longitude = query["longitude"].flatMap(Double.init) {
                self = .newZoneAt(latitude: latitude, longitude: longitude)
            } else {
                self = .newZone
            }
        case ("zone", 2) where rest[0] == "edit": self = .zone(entityId: rest[1])
        case ("users", 0): self = .users
        case ("devices", 2) where rest[0] == "device": self = .device(deviceId: rest[1])
        case ("integrations", 2) where rest[0] == "integration": self = .integration(domain: rest[1])
        case ("integrations", 2) where rest == ["dashboard", "add"]:
            self = .addIntegration(domain: query["domain"], brand: query["brand"])
        case ("application_credentials", 0): self = .applicationCredentials
        case ("helpers", 1) where rest[0] == "add": self = .addHelper(domain: query["domain"])
        case ("entities", 2) where rest[0] == "entity": self = .entitySettings(entityId: rest[1])
        case ("entities", 3) where rest[0] == "entity" && rest[2] == "labels":
            self = .entityLabels(entityId: rest[1])
        case ("entities", 3) where rest[0] == "entity" && rest[2] == "voice":
            self = .entityVoice(entityId: rest[1])
        default: return nil
        }
    }

    /// Whether the route's page is itself an editor, with a way to save and one to leave, rather
    /// than a page that opens editors: how it leaves depends on how it is shown.
    public var isEditor: Bool {
        switch self {
        case .entitySettings, .entityLabels, .entityVoice, .addHelper, .addIntegration: true
        default: false
        }
    }

    /// The address the route is written as.
    public var address: String {
        switch self {
        case .areas: "/config/areas/dashboard"
        case let .area(areaId): "/config/areas/area/\(areaId)"
        case .labels: "/config/labels"
        case let .categories(scope): "/config/category/\(scope.rawValue)"
        case .tags: "/config/tags"
        case .people: "/config/person"
        case let .person(personId): "/config/person/edit/\(personId)"
        case .zones: "/config/zone"
        case .newZone: "/config/zone/new"
        case let .newZoneAt(latitude, longitude):
            Self.withQuery("/config/zone/new", ["latitude": "\(latitude)", "longitude": "\(longitude)"])
        case let .zone(entityId): "/config/zone/edit/\(entityId)"
        case .users: "/config/users"
        case let .device(deviceId): "/config/devices/device/\(deviceId)"
        case let .integration(domain): "/config/integrations/integration/\(domain)"
        case let .addIntegration(domain, brand):
            Self.withQuery("/config/integrations/dashboard/add", ["domain": domain, "brand": brand])
        case .applicationCredentials: "/config/application_credentials"
        case let .addHelper(domain): Self.withQuery("/config/helpers/add", ["domain": domain])
        case let .entitySettings(entityId): "/config/entities/entity/\(entityId)"
        case let .entityLabels(entityId): "/config/entities/entity/\(entityId)/labels"
        case let .entityVoice(entityId): "/config/entities/entity/\(entityId)/voice"
        }
    }

    private static func withQuery(_ path: String, _ query: [String: String?]) -> String {
        var components = URLComponents()
        components.path = path
        let items = query.compactMap { name, value in value.map { URLQueryItem(name: name, value: $0) } }
            .sorted { $0.name < $1.name }
        components.queryItems = items.isEmpty ? nil : items
        return components.string ?? path
    }
}
