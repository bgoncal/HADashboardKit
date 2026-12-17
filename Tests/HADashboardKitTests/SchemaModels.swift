import Foundation

/// Which source files of the package read each of the frontend's configuration interfaces:
/// `Fixtures/schema-models.json`, kept by hand.
struct SchemaModels: Decodable {
    /// Options no model has to read, each with why.
    let ignoredOptions: [String: String]
    /// Interfaces held to the options they declare themselves and not to those of what they
    /// extend, each with why.
    let ownOptionsOnly: [String: String]
    /// The files that read an interface's options, relative to `Sources/HADashboardKit`.
    let models: [String: [String]]

    static let current: SchemaModels = SchemaFixture.decode("schema-models.json")
}
