/// The three families an amount can belong to; an ingredient uses one family consistently.
public enum QuantityFamily: String, Sendable, Hashable, Codable, CaseIterable {
    /// Amounts measured in grams.
    case mass
    /// Amounts measured in millilitres.
    case volume
    /// Amounts counted as items.
    case count
}

/// An amount of any one family, so a record can hold mass, volume or count while each family stays type-safe elsewhere.
///
/// Match on the case to get the typed `Quantity`; amounts of different families cannot be added by accident
/// because `adding` returns nil for a mismatch.
public enum AnyQuantity: Sendable, Hashable, Codable {
    /// An amount of mass in grams.
    case mass(MassQuantity)
    /// An amount of volume in millilitres.
    case volume(VolumeQuantity)
    /// An amount counted as items.
    case count(CountQuantity)

    /// The family of this amount.
    public var family: QuantityFamily {
        switch self {
        case .mass: return .mass
        case .volume: return .volume
        case .count: return .count
        }
    }

    /// The amount in the base unit of its family (grams, millilitres or a count).
    public var baseAmount: Double {
        switch self {
        case .mass(let quantity): return quantity.baseAmount
        case .volume(let quantity): return quantity.baseAmount
        case .count(let quantity): return quantity.baseAmount
        }
    }

    /// The sum of two amounts of the same family, or nil when the families differ.
    public func adding(_ other: AnyQuantity) -> AnyQuantity? {
        switch (self, other) {
        case (.mass(let left), .mass(let right)): return .mass(left + right)
        case (.volume(let left), .volume(let right)): return .volume(left + right)
        case (.count(let left), .count(let right)): return .count(left + right)
        default: return nil
        }
    }

    /// The same amount with its sign flipped.
    public var negated: AnyQuantity {
        switch self {
        case .mass(let quantity): return .mass(-quantity)
        case .volume(let quantity): return .volume(-quantity)
        case .count(let quantity): return .count(-quantity)
        }
    }
}
