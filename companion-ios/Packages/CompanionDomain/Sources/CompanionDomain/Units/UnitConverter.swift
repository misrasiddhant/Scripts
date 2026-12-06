/// Units a mass can be entered or shown in.
public enum MassUnit: Sendable, Hashable, CaseIterable {
    case grams
    case kilograms
}

/// Units a volume can be entered or shown in; teaspoons, tablespoons and cups are metric culinary measures.
public enum VolumeUnit: Sendable, Hashable, CaseIterable {
    case millilitres
    case litres
    case teaspoons
    case tablespoons
    case cups
}

/// Converts between base-unit quantities and entry or display units, and between mass and volume by density.
///
/// All methods are pure. Negative amounts convert like positive ones (the sign is kept), and zero stays zero.
public struct UnitConverter: Sendable, Hashable {
    /// Creates a converter; it holds no state.
    public init() {}

    /// Millilitres in one unit of the given volume unit.
    private func millilitres(per unit: VolumeUnit) -> Double {
        switch unit {
        case .millilitres: return 1
        case .litres: return UnitConstants.millilitresPerLitre
        case .teaspoons: return UnitConstants.millilitresPerTeaspoon
        case .tablespoons: return UnitConstants.millilitresPerTablespoon
        case .cups: return UnitConstants.millilitresPerCup
        }
    }

    /// Grams in one unit of the given mass unit.
    private func grams(per unit: MassUnit) -> Double {
        switch unit {
        case .grams: return 1
        case .kilograms: return UnitConstants.gramsPerKilogram
        }
    }

    /// Shows a mass as a number in the chosen unit.
    public func amount(of mass: MassQuantity, in unit: MassUnit) -> Double {
        mass.grams / grams(per: unit)
    }

    /// Turns a number typed in the chosen mass unit into a stored mass.
    public func mass(_ amount: Double, in unit: MassUnit) -> MassQuantity {
        MassQuantity(grams: amount * grams(per: unit))
    }

    /// Shows a volume as a number in the chosen unit.
    public func amount(of volume: VolumeQuantity, in unit: VolumeUnit) -> Double {
        volume.millilitres / millilitres(per: unit)
    }

    /// Turns a number typed in the chosen volume unit into a stored volume.
    public func volume(_ amount: Double, in unit: VolumeUnit) -> VolumeQuantity {
        VolumeQuantity(millilitres: amount * millilitres(per: unit))
    }

    /// Converts a volume to a mass using a density in grams per millilitre; nil when the density is not positive.
    public func mass(of volume: VolumeQuantity, gramsPerMillilitre density: Double) -> MassQuantity? {
        guard density > 0 else { return nil }
        return MassQuantity(grams: volume.millilitres * density)
    }

    /// Converts a mass to a volume using a density in grams per millilitre; nil when the density is not positive.
    public func volume(of mass: MassQuantity, gramsPerMillilitre density: Double) -> VolumeQuantity? {
        guard density > 0 else { return nil }
        return VolumeQuantity(millilitres: mass.grams / density)
    }

    /// Rounds an amount to the nearest multiple of a step for display; a step of zero or less changes nothing.
    public func rounded(_ amount: Double, toStep step: Double) -> Double {
        guard step > 0 else { return amount }
        return (amount / step).rounded() * step
    }

    /// The natural rounding step for showing a mass in the given unit.
    public func roundingStep(for unit: MassUnit) -> Double {
        switch unit {
        case .grams: return UnitConstants.gramRoundingStep
        case .kilograms: return UnitConstants.thousandUnitRoundingStep
        }
    }

    /// The natural rounding step for showing a volume in the given unit.
    public func roundingStep(for unit: VolumeUnit) -> Double {
        switch unit {
        case .millilitres: return UnitConstants.millilitreRoundingStep
        case .litres: return UnitConstants.thousandUnitRoundingStep
        case .teaspoons, .tablespoons, .cups: return UnitConstants.spoonAndCupRoundingStep
        }
    }

    /// The natural rounding step for showing a count.
    public var countRoundingStep: Double {
        UnitConstants.countRoundingStep
    }

    /// A mass shown in a unit and rounded to that unit's natural step.
    public func displayAmount(of mass: MassQuantity, in unit: MassUnit) -> Double {
        rounded(amount(of: mass, in: unit), toStep: roundingStep(for: unit))
    }

    /// A volume shown in a unit and rounded to that unit's natural step.
    public func displayAmount(of volume: VolumeQuantity, in unit: VolumeUnit) -> Double {
        rounded(amount(of: volume, in: unit), toStep: roundingStep(for: unit))
    }
}
