import Foundation

/// What the page that presents Home Assistant Cloud to someone not signed in lists
/// (`cloud-start`'s `FEATURES`), in its order, by the key of its words.
public enum CloudStartFeature: String, CaseIterable, Sendable {
    case support = "feature_support"
    case remote = "feature_remote"
    case backup = "feature_backup"
    case voiceControl = "feature_voice_control"
    case voiceQuality = "feature_voice_quality"
    case companion = "feature_companion"
}
