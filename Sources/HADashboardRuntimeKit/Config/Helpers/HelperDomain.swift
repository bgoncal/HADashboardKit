import Foundation

/// The domains whose entities are helpers made in the interface (`HELPER_DOMAINS`).
public enum HelperDomain: String, CaseIterable, Sendable {
    case inputBoolean = "input_boolean"
    case inputButton = "input_button"
    case inputText = "input_text"
    case inputNumber = "input_number"
    case inputDatetime = "input_datetime"
    case inputSelect = "input_select"
    case counter
    case timer
    case schedule
}
