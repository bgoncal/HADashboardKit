/// The weights CSS has a word for that is not relative to the text around it.
enum ThemeFontWeightKeyword: String, CaseIterable {
    case normal
    case bold

    var weight: Double {
        switch self {
        case .normal: 400
        case .bold: 700
        }
    }
}
