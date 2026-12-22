import Foundation

/// What a Z-Wave device's page says above what the device is (`getZwaveDeviceAlerts`): that the
/// device uses a configuration file of the user's own, then the device database's comments.
public enum ZWaveJSDeviceAlerts {
    /// - Parameter customConfiguration: the words for a device that uses a custom configuration
    ///   file (`ui.panel.config.zwave_js.device_info.custom_device_config`).
    public static func alerts(from alerts: ZWaveJSNodeAlerts?, customConfiguration: String) -> [ZWaveJSNodeComment] {
        var comments: [ZWaveJSNodeComment] = []
        if alerts?.isEmbedded == false {
            comments.append(ZWaveJSNodeComment(level: .info, text: customConfiguration))
        }
        return comments + (alerts?.comments ?? [])
    }
}
