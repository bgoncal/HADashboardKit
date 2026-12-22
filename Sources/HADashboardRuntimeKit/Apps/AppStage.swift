import Foundation

/// How settled an app is (`AddonStage` in `src/data/hassio/addon.ts`). A stage this version does
/// not know reads as ``unknown``.
public enum AppStage: String, CaseIterable, Sendable {
    case stable
    case experimental
    case deprecated
    case unknown

    public init(_ text: String?) {
        self = text.flatMap(AppStage.init(rawValue:)) ?? .unknown
    }
}
