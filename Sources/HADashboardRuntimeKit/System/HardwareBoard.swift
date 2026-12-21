import Foundation

/// The boards Home Assistant OS runs on, by the name the Supervisor gives them, as the frontend
/// names them (`BOARD_NAMES`).
public enum HardwareBoard {
    /// The board's name for people, or `nil` for one the frontend does not name.
    public static func name(of board: String) -> String? {
        names[board]
    }

    private static let names: [String: String] = [
        "odroid-n2": "Home Assistant Blue / ODROID-N2",
        "odroid-xu4": "ODROID-XU4",
        "odroid-c2": "ODROID-C2",
        "odroid-c4": "ODROID-C4",
        "rpi": "Raspberry Pi",
        "rpi0": "Raspberry Pi Zero",
        "rpi0-w": "Raspberry Pi Zero W",
        "rpi2": "Raspberry Pi 2",
        "rpi3": "Raspberry Pi 3 (32-bit)",
        "rpi3-64": "Raspberry Pi 3",
        "rpi4": "Raspberry Pi 4 (32-bit)",
        "rpi4-64": "Raspberry Pi 4",
        "tinker": "ASUS Tinker Board",
        "khadas-vim3": "Khadas VIM3",
        "generic-aarch64": "Generic AArch64",
        "ova": "Virtual Machine",
        "generic-x86-64": "Generic x86-64",
        "intel-nuc": "Intel NUC",
        "yellow": "Home Assistant Yellow",
    ]
}
