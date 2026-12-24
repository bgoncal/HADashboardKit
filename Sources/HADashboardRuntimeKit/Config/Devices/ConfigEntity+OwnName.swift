import Foundation

extension ConfigEntity {
    /// What stands between the device's name and the entity's: the dash before the space it starts
    /// with, so that it goes too.
    private static let separators = [" - ", ": ", " "]

    /// The entity's name beside its device's (`computeEntityEntryName`): without the device's name
    /// in front, and `nil` for the entity that is the device's main feature.
    func ownName(deviceName: String) -> String? {
        guard let name = [name, originalName].compactMap({ $0 }).first(where: { !$0.isEmpty }),
              name != deviceName else {
            return nil
        }
        guard !deviceName.isEmpty else {
            return name
        }
        for separator in Self.separators {
            guard let prefix = name.range(of: deviceName + separator, options: [.caseInsensitive, .anchored]),
                  prefix.upperBound < name.endIndex else {
                continue
            }
            let rest = String(name[prefix.upperBound...])
            // A first word with a capital in it, such as a brand's name, is left as it is.
            let firstWord = rest.prefix { $0 != " " }
            return firstWord.contains(where: \.isUppercase) ? rest : rest.leadingCapitalized
        }
        return name
    }
}
