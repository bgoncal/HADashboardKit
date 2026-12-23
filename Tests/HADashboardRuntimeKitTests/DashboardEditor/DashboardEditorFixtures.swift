import Foundation
import HADashboardKit
import HADashboardRuntimeKit

/// The configurations the editing model is tried on, read from where the tests are.
enum DashboardEditorFixtures: String, CaseIterable {
    /// The demo server's dashboard with every kind of card, as `lovelace/config` answered.
    case everyCard = "every-card"
    /// What users write by hand: custom cards, keys the frontend does not know, options that are
    /// null, badges and sections in their old forms, a view of a third-party layout.
    case customCards = "custom-cards"

    var json: Any {
        get throws {
            let url = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
                .appendingPathComponent("Fixtures/\(rawValue).json")
            return try JSONSerialization.jsonObject(with: Data(contentsOf: url))
        }
    }

    var document: DashboardDocument {
        get throws {
            try DashboardDocument(raw: HADashboardValue(preserving: json))
        }
    }
}
