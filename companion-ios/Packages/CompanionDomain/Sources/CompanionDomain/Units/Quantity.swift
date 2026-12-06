/// Marks a family of amounts that can be added together, so different families never mix.
public protocol QuantityKind: Sendable {}

/// The mass family, stored in grams.
public enum MassKind: QuantityKind {}

/// The volume family, stored in millilitres.
public enum VolumeKind: QuantityKind {}

/// The count family, stored as a number of items.
public enum CountKind: QuantityKind {}

/// An amount in the base unit of one family (grams, millilitres or a count), so stored amounts are never ambiguous.
///
/// The `Kind` parameter is a phantom type: it holds no data but makes `Quantity<MassKind>` and
/// `Quantity<VolumeKind>` different types. Adding or subtracting them is therefore a compile error, for example
/// `MassQuantity(grams: 500) + VolumeQuantity(millilitres: 250)` does not compile. Only a density
/// (see `UnitConverter`) can turn one family into another.
///
/// Negative amounts are allowed because ledger adjustments subtract stock; this type does not clamp them.
/// Kilograms, litres, cups and spoons are never stored, only used to enter or display an amount.
public struct Quantity<Kind: QuantityKind>: Sendable {
    /// The amount in the base unit of the family (grams, millilitres or a count).
    public let baseAmount: Double

    /// Creates a quantity directly from a base-unit amount; the typed initialisers below are preferred.
    public init(baseAmount: Double) {
        self.baseAmount = baseAmount
    }

    /// A quantity of zero, the neutral value for sums.
    public static var zero: Quantity<Kind> {
        Quantity<Kind>(baseAmount: 0)
    }
}

/// An amount of mass, stored in grams.
public typealias MassQuantity = Quantity<MassKind>

/// An amount of volume, stored in millilitres.
public typealias VolumeQuantity = Quantity<VolumeKind>

/// A number of items, stored as a count.
public typealias CountQuantity = Quantity<CountKind>

extension Quantity: Hashable {
    /// Two quantities are equal when their base amounts are equal.
    public static func == (lhs: Quantity<Kind>, rhs: Quantity<Kind>) -> Bool {
        lhs.baseAmount == rhs.baseAmount
    }

    /// Hashes the base amount so equal quantities hash equally.
    public func hash(into hasher: inout Hasher) {
        hasher.combine(baseAmount)
    }
}

extension Quantity: Comparable {
    /// Orders quantities of the same family by base amount.
    public static func < (lhs: Quantity<Kind>, rhs: Quantity<Kind>) -> Bool {
        lhs.baseAmount < rhs.baseAmount
    }
}

extension Quantity: Codable {
    /// Decodes a quantity from a single number holding the base amount.
    public init(from decoder: any Decoder) throws {
        let container = try decoder.singleValueContainer()
        self.init(baseAmount: try container.decode(Double.self))
    }

    /// Encodes a quantity as a single number holding the base amount.
    public func encode(to encoder: any Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(baseAmount)
    }
}

extension Quantity {
    /// Adds two quantities of the same family.
    public static func + (lhs: Quantity<Kind>, rhs: Quantity<Kind>) -> Quantity<Kind> {
        Quantity<Kind>(baseAmount: lhs.baseAmount + rhs.baseAmount)
    }

    /// Subtracts one quantity from another of the same family; the result may be negative.
    public static func - (lhs: Quantity<Kind>, rhs: Quantity<Kind>) -> Quantity<Kind> {
        Quantity<Kind>(baseAmount: lhs.baseAmount - rhs.baseAmount)
    }

    /// Scales a quantity by a plain factor, for example doubling a recipe amount.
    public static func * (lhs: Quantity<Kind>, factor: Double) -> Quantity<Kind> {
        Quantity<Kind>(baseAmount: lhs.baseAmount * factor)
    }

    /// Flips the sign of a quantity.
    public static prefix func - (operand: Quantity<Kind>) -> Quantity<Kind> {
        Quantity<Kind>(baseAmount: -operand.baseAmount)
    }

    /// Adds a quantity of the same family in place.
    public static func += (lhs: inout Quantity<Kind>, rhs: Quantity<Kind>) {
        lhs = lhs + rhs
    }
}

extension Quantity where Kind == MassKind {
    /// Creates a mass from grams, the base unit.
    public init(grams: Double) {
        self.init(baseAmount: grams)
    }

    /// Creates a mass from kilograms, converting to grams at once.
    public init(kilograms: Double) {
        self.init(baseAmount: kilograms * UnitConstants.gramsPerKilogram)
    }

    /// The amount in grams.
    public var grams: Double {
        baseAmount
    }

    /// The amount in kilograms, for display.
    public var kilograms: Double {
        baseAmount / UnitConstants.gramsPerKilogram
    }
}

extension Quantity where Kind == VolumeKind {
    /// Creates a volume from millilitres, the base unit.
    public init(millilitres: Double) {
        self.init(baseAmount: millilitres)
    }

    /// Creates a volume from litres, converting to millilitres at once.
    public init(litres: Double) {
        self.init(baseAmount: litres * UnitConstants.millilitresPerLitre)
    }

    /// The amount in millilitres.
    public var millilitres: Double {
        baseAmount
    }

    /// The amount in litres, for display.
    public var litres: Double {
        baseAmount / UnitConstants.millilitresPerLitre
    }
}

extension Quantity where Kind == CountKind {
    /// Creates a count of items, the base unit.
    public init(count: Double) {
        self.init(baseAmount: count)
    }

    /// The number of items.
    public var count: Double {
        baseAmount
    }
}
