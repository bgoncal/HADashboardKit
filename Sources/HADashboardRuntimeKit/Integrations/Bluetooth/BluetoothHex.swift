import Foundation

/// How the device information writes an advertisement's bytes.
public enum BluetoothHex {
    /// `showDataAsHex`: hexadecimal text two digits at a time, each as `0xAB`, with spaces
    /// between. A digit left over at the end is dropped, as the frontend's match drops it.
    public static func bytes(_ text: String) -> String {
        let characters = Array(text)
        return stride(from: 0, to: characters.count - 1, by: 2)
            .map { "0x" + String(characters[$0 ... $0 + 1]).uppercased() }
            .joined(separator: " ")
    }
}
