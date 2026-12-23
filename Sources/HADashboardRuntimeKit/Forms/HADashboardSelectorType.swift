import Foundation

/// The kinds of selector the frontend draws a field for (`src/data/selector.ts`), by the key a
/// selector is written under: `{"entity": {...}}` is an entity selector.
public enum HADashboardSelectorType: String, CaseIterable, Sendable {
    case action
    case addon
    case app
    case area
    case areasDisplay = "areas_display"
    case assistPipeline = "assist_pipeline"
    case attribute
    case automationBehavior = "automation_behavior"
    case backupLocation = "backup_location"
    case boolean
    case buttonToggle = "button_toggle"
    case choose
    case colorRGB = "color_rgb"
    case colorTemp = "color_temp"
    case condition
    case configEntry = "config_entry"
    case constant
    case conversationAgent = "conversation_agent"
    case country
    case date
    case datetime
    case device
    case deviceClass = "device_class"
    case duration
    case entity
    case entityName = "entity_name"
    case file
    case floor
    case icon
    case label
    case language
    case location
    case media
    case navigation
    case number
    case numericThreshold = "numeric_threshold"
    case object
    case period
    case qrCode = "qr_code"
    case select
    case selector
    case serialPort = "serial_port"
    case state
    case stateClass = "state_class"
    case statistic
    case stt
    case target
    case template
    case text
    case theme
    case time
    case timezone
    case trigger
    case tts
    case ttsVoice = "tts_voice"
    case uiAction = "ui_action"
    case uiCardFeatures = "ui_card_features"
    case uiClockDateFormat = "ui_clock_date_format"
    case uiClockTimeFormat = "ui_clock_time_format"
    case uiColor = "ui_color"
    case uiCondition = "ui_condition"
    case uiEntityContent = "ui_entity_content"
    case uiStateContent = "ui_state_content"
    case uiTimeFormat = "ui_time_format"
    case unitOfMeasurement = "unit_of_measurement"
    /// A selector this package does not know, kept with what was written for it.
    case unknown
}
