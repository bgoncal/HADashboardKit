/// What the parts of a picture glance card do, as the frontend's `hui-picture-glance-card` has it.
extension HADashboardPictureGlanceCard {
    /// Whether an entity is among the ones a tap switches, which the card keeps apart from the ones
    /// that open their details.
    public func switches(_ row: HADashboardPictureGlanceEntity) -> Bool {
        !forcesDialog && Domain(entityId: row.entity)?.togglesOnTap == true
    }

    /// The entity the picture itself stands for.
    public var pictureEntity: String? {
        entity ?? cameraImage ?? imageEntity
    }

    /// Whether a tap on the picture does something: what the card says, or else the details of the
    /// entity the picture stands for.
    public var pictureActs: Bool {
        tapAction.map(\.isActionable) ?? (pictureEntity != nil)
    }
}
