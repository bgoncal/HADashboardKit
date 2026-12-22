import Foundation

/// Where the companion app can hand a shared Matter device to on the phone (`MatterShareTarget`).
public enum MatterShareTarget: String, CaseIterable, Sendable {
    case appleHome = "apple_home"
    case appChooser = "app_chooser"

    /// The target the app offers for a device made ready with `parameters`
    /// (`matterShareTargetExternal`): Apple Home when the app can add to it; else the app chooser,
    /// which opens a window of its own and so needs the discriminator and the timeout; else none.
    public static func target(
        canShareToAppleHome: Bool,
        canShareToOtherApps: Bool,
        parameters: MatterCommissioningParameters?
    ) -> MatterShareTarget? {
        guard let parameters else {
            return nil
        }
        if canShareToAppleHome {
            return .appleHome
        }
        if canShareToOtherApps, parameters.discriminator != nil, parameters.commissioningTimeout != nil {
            return .appChooser
        }
        return nil
    }
}
