/// The widths a `screen` condition tells apart (`BREAKPOINTS` of `ha-card-condition-screen`).
public enum DashboardScreenSize: String, CaseIterable, Sendable {
    case mobile, tablet, desktop, wide

    /// The narrowest screen of the size.
    public var minimumWidth: Int {
        switch self {
        case .mobile: 0
        case .tablet: 768
        case .desktop: 1024
        case .wide: 1280
        }
    }

    /// The media query that holds on these sizes: sizes beside each other are one range.
    public static func mediaQuery(for sizes: Set<DashboardScreenSize>) -> String {
        var ranges: [(first: Int, last: Int)] = []
        for (index, size) in allCases.enumerated() where sizes.contains(size) {
            if let last = ranges.last, last.last == index - 1 {
                ranges[ranges.count - 1].last = index
            } else {
                ranges.append((index, index))
            }
        }
        return ranges.map { range in
            let minimum = "(min-width: \(allCases[range.first].minimumWidth)px)"
            guard allCases.indices.contains(range.last + 1) else {
                return minimum
            }
            return "\(minimum) and (max-width: \(allCases[range.last + 1].minimumWidth - 1)px)"
        }
        .joined(separator: ", ")
    }

    /// The sizes a media query holds on, `nil` when it is none this editor writes.
    public static func sizes(of mediaQuery: String) -> Set<DashboardScreenSize>? {
        guard !mediaQuery.isEmpty else {
            return []
        }
        // Every set of the four sizes.
        let sets = (1 ..< 1 << allCases.count).map { bits in
            Set(allCases.enumerated().filter { bits & 1 << $0.offset != 0 }.map(\.element))
        }
        return sets.first { Self.mediaQuery(for: $0) == mediaQuery }
    }
}
