public extension [HADashboardElement] {
    /// The elements shown: each but the conditional ones, and the elements of those whose conditions
    /// hold, in their place.
    func visible(in context: HADashboardConditionContext) -> [HADashboardElement] {
        flatMap { element -> [HADashboardElement] in
            guard element.kind == .conditional else {
                return [element]
            }
            return element.conditions.areMet(in: context) ? element.elements.visible(in: context) : []
        }
    }
}
