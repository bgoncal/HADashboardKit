import Foundation
import HAKit

/// What a gauge card says of its entity: the number the dial points at, how it is written and the
/// colours the dial has. The rules of the frontend's `hui-gauge-card`.
public struct GaugeReading: Equatable {
    /// A colour of the dial, by the number it starts at.
    public struct Level: Equatable {
        public let from: Double
        /// The colour as the card names it, or `nil` for the frontend's own, `--info-color`.
        public let colorName: String?
    }

    public let value: Double
    /// The number as the card writes it, or what the band it has reached is called.
    public let text: String
    /// The bands a needle moves over. Empty without a needle, whose dial has one colour.
    public let levels: [Level]
    /// The colour of a dial without a needle, or `nil` for the frontend's own.
    public let colorName: String?

    /// `nil` for an entity with no number to show, which the frontend says in place of the dial.
    public init?(card: HADashboardGaugeCard, entity: HAEntity, presenter: DashboardEntityPresenter) {
        guard let value = Self.value(of: card, entity: entity) else {
            return nil
        }
        let segments = card.segments.sorted { $0.from < $1.from }
        let reached = segments.last { $0.from <= value }
        self.value = value
        if card.hasNeedle {
            self.levels = segments.isEmpty
                ? [Level(from: card.min, colorName: card.color)]
                : segments.map { Level(from: $0.from, colorName: $0.color) }
            self.colorName = nil
        } else {
            self.levels = []
            self.colorName = segments.isEmpty ? card.color : reached?.color
        }
        if card.hasNeedle, let label = reached?.label, !label.isEmpty {
            self.text = label
        } else {
            self.text = Self.text(of: value, card: card, entity: entity, presenter: presenter)
        }
    }

    private static func value(of card: HADashboardGaugeCard, entity: HAEntity) -> Double? {
        guard entity.state != Domain.State.unavailable.rawValue else {
            return nil
        }
        guard let attribute = card.attribute else {
            return Double(entity.state).flatMap { $0.isFinite ? $0 : nil }
        }
        return DashboardEntityAttributes(entity).number(attribute)
    }

    private static func text(
        of value: Double,
        card: HADashboardGaugeCard,
        entity: HAEntity,
        presenter: DashboardEntityPresenter
    ) -> String {
        if let unit = card.unit {
            guard !unit.isEmpty else {
                return presenter.number(value)
            }
            return presenter.number(value) + (unit == "%" ? "" : " ") + unit
        }
        return card.attribute.map { presenter.attributeText($0, of: entity) } ?? presenter.stateText(entity)
    }
}
