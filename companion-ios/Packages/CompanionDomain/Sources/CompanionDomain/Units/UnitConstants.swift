/// Named conversion factors and rounding steps, so no unit maths uses a bare number.
public enum UnitConstants {
    /// Grams in one kilogram.
    public static let gramsPerKilogram: Double = 1000

    /// Millilitres in one litre.
    public static let millilitresPerLitre: Double = 1000

    /// Millilitres in one metric teaspoon.
    public static let millilitresPerTeaspoon: Double = 5

    /// Millilitres in one metric tablespoon.
    public static let millilitresPerTablespoon: Double = 15

    /// Millilitres in one metric cup.
    public static let millilitresPerCup: Double = 240

    /// Display rounding step for grams: whole grams.
    public static let gramRoundingStep: Double = 1

    /// Display rounding step for millilitres: whole millilitres.
    public static let millilitreRoundingStep: Double = 1

    /// Display rounding step for kilograms and litres: ten grams or millilitres.
    public static let thousandUnitRoundingStep: Double = 0.01

    /// Display rounding step for teaspoons, tablespoons and cups: a quarter.
    public static let spoonAndCupRoundingStep: Double = 0.25

    /// Display rounding step for counts: a half item.
    public static let countRoundingStep: Double = 0.5
}
