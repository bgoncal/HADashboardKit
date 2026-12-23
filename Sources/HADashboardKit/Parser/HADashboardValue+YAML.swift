import Foundation
import Yams

public extension HADashboardValue {
    /// Reads a YAML document.
    ///
    /// YAML is read as Home Assistant reads it: an unquoted `on` or `off` is a boolean, which is why
    /// a state in a dashboard is written `"on"`. A `!include` or `!secret` tag is not resolved (the
    /// app has no access to the files they point at) and reads as its plain text.
    init(yaml: String) throws {
        do {
            self = try HADashboardValue(any: Yams.load(yaml: yaml))
        } catch {
            throw HADashboardParserError.invalidYAML(String(describing: error))
        }
    }

    /// Reads a YAML document with the keys whose value is null, for a configuration that is edited and
    /// written back whole.
    init(preservingYAML yaml: String) throws {
        do {
            self = try HADashboardValue(preserving: Yams.load(yaml: yaml))
        } catch {
            throw HADashboardParserError.invalidYAML(String(describing: error))
        }
    }

    /// Reads a JSON document, for example the reply to `lovelace/config`.
    init(json: Data) throws {
        do {
            self = try HADashboardValue(any: JSONSerialization.jsonObject(with: json, options: [.fragmentsAllowed]))
        } catch {
            throw HADashboardParserError.invalidJSON(error.localizedDescription)
        }
    }
}
