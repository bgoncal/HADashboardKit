import Foundation

/// The sources of a device tracker that scan for devices rather than locate them
/// (`SCANNER_SOURCE_TYPES`): one of these is home when it is seen, in the zone the user picks.
public enum RegistriesScannerSourceType: String, CaseIterable, Sendable {
    case router
    case bluetooth
    case bluetoothLE = "bluetooth_le"
    case unknown

    /// The three the frontend offers a zone for.
    public static let scanners: [RegistriesScannerSourceType] = [.router, .bluetooth, .bluetoothLE]
}
