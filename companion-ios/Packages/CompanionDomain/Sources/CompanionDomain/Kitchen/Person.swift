/// A person the kitchen plans for.
public struct Person: Sendable, Hashable, Codable {
    /// The stable identifier.
    public let id: PersonID
    /// The person's name.
    public let name: String
    /// Whether the person is part of the household that is cooked for.
    public let isHouseholdMember: Bool
    /// The person's own nutrition target, when set.
    public let nutritionTarget: NutritionTarget?

    /// Creates a person.
    public init(id: PersonID, name: String, isHouseholdMember: Bool, nutritionTarget: NutritionTarget?) {
        self.id = id
        self.name = name
        self.isHouseholdMember = isHouseholdMember
        self.nutritionTarget = nutritionTarget
    }
}
