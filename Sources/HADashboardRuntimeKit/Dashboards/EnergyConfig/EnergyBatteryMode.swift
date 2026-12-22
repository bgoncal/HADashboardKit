import Foundation

/// What a battery measures (`BatteryMode` of the frontend's `power-config.ts`).
public enum EnergyBatteryMode: String, CaseIterable, Sendable {
    /// One sensor for what goes in and one for what comes out.
    case total
    /// Separate sensors for charging from the grid and from solar, and discharging to the home
    /// and to the grid.
    case directions
}
