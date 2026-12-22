import Foundation

/// Something wrong with an item of the energy configuration (`EnergyValidationIssue`): what it
/// is, the entities it is about with the value that is wrong, and what its words are filled with.
public struct EnergyConfigIssue: Equatable, Sendable, Identifiable {
    public let type: String
    public let affectedEntities: [AffectedEntity]
    public let placeholders: [String: String]

    public struct AffectedEntity: Equatable, Sendable {
        public let entityId: String
        /// The state, unit or class that is wrong, when the server says it.
        public let detail: String?

        public init(entityId: String, detail: String? = nil) {
            self.entityId = entityId
            self.detail = detail
        }

        /// "sensor.gas (ft³)"
        public var text: String {
            detail.map { "\(entityId) (\($0))" } ?? entityId
        }
    }

    public var id: String {
        type + affectedEntities.map(\.entityId).joined(separator: ",")
    }

    public init(type: String, affectedEntities: [AffectedEntity] = [], placeholders: [String: String] = [:]) {
        self.type = type
        self.affectedEntities = affectedEntities
        self.placeholders = placeholders
    }

    public init?(value: HADashboardValue) {
        guard let type = value["type"]?.stringValue else {
            return nil
        }
        let entities = (value["affected_entities"]?.arrayValue ?? []).compactMap { pair -> AffectedEntity? in
            // An entity's id is text: a pair that starts with anything else is not about an entity.
            guard let parts = pair.arrayValue, case let .string(entityId)? = parts.first else {
                return nil
            }
            let detail = parts.dropFirst().first.flatMap { detail -> String? in
                switch detail {
                case let .string(text):
                    return text.isEmpty ? nil : text
                case let .number(number) where number != 0:
                    // Written without a needless fraction; 0 is no value, as in the frontend.
                    return number == number.rounded() && abs(number) < 1e15 ? String(Int(number)) : String(number)
                default:
                    return nil
                }
            }
            return AffectedEntity(entityId: entityId, detail: detail)
        }
        self.init(
            type: type,
            affectedEntities: entities,
            placeholders: value["translation_placeholders"]?.objectValue?.compactMapValues(\.stringValue) ?? [:]
        )
    }

    /// The issue that links to the recorder's documentation.
    public static let recorderUntracked = "recorder_untracked"
}
