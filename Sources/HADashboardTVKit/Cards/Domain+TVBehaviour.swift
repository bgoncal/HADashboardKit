#if os(tvOS)
extension Domain {
    /// Whether selecting an entity of this kind acts on it at once. Locks, covers and alarms are not
    /// among them: they open their details first, so that a stray press does not open the house.
    var actsWhenSelected: Bool {
        togglesOnTap && self != .valve && self != .automation || tileIconPresses
    }
}
#endif
