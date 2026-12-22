import Foundation

/// How a Wi-Fi network is joined (`WifiConfiguration.auth`).
public enum SupervisorWifiAuth: String, CaseIterable, Sendable {
    case open
    case wep
    case wpaPSK = "wpa-psk"
    case sae
    case unknown

    /// The ways the form offers, in its order.
    public static let offered: [SupervisorWifiAuth] = [.open, .wep, .wpaPSK, .sae]
}
