import Foundation

/// How a network's home id is written.
public enum ZWaveJSHomeId {
    /// `formatHomeIdAsHex`: `0x` and the id in upper-case hexadecimal, eight digits at least.
    public static func hex(_ homeId: Int) -> String {
        let digits = String(homeId, radix: 16, uppercase: true)
        return "0x" + String(repeating: "0", count: max(0, 8 - digits.count)) + digits
    }
}
