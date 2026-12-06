import Foundation
import SwiftData

/// The stored form of a `NutritionTarget`.
@Model
public final class NutritionTargetRecord {
    /// The domain identifier (`NutritionTargetID.rawValue`).
    public var identifier: String = ""
    /// The identifier of the person this target is for (`PersonID.rawValue`).
    public var personIdentifier: String = ""
    /// Daily calories in kilocalories.
    public var calories: Int = 0
    /// Share of calories from protein, in percent.
    public var proteinPercent: Int = 0
    /// Share of calories from carbohydrate, in percent.
    public var carbsPercent: Int = 0
    /// Share of calories from fat, in percent.
    public var fatPercent: Int = 0
    /// Whether this is the default target.
    public var isDefault: Bool = false

    /// The person; the inverse is `PersonRecord.nutritionTarget`.
    public var person: PersonRecord? = nil

    /// Creates an empty record; every property starts at its default value.
    public init() {}
}
