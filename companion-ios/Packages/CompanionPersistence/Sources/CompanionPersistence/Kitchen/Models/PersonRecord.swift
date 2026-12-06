import Foundation
import SwiftData

/// The stored form of a `Person`; the person's own nutrition target is a related `NutritionTargetRecord`.
@Model
public final class PersonRecord {
    /// The domain identifier (`PersonID.rawValue`).
    public var identifier: String = ""
    /// The person's name.
    public var name: String = ""
    /// Whether the person is part of the household that is cooked for.
    public var isHouseholdMember: Bool = false

    /// The person's own nutrition target; it is deleted with the person.
    @Relationship(deleteRule: .cascade, inverse: \NutritionTargetRecord.person)
    public var nutritionTarget: NutritionTargetRecord? = nil

    /// Creates an empty record; every property starts at its default value.
    public init() {}
}
