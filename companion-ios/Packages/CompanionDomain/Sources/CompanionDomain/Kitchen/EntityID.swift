/// A typed identifier, so a recipe identifier can never be passed where an ingredient identifier is expected.
///
/// The `Entity` parameter is a phantom type: it holds no data but makes `EntityID<Recipe>` and
/// `EntityID<Ingredient>` different types. For example `let wrong: IngredientID = recipe.id` does not compile.
public struct EntityID<Entity>: Sendable {
    /// The identifier text, for example a UUID string assigned by the persistence layer.
    public let rawValue: String

    /// Creates an identifier from its text.
    public init(rawValue: String) {
        self.rawValue = rawValue
    }
}

extension EntityID: Hashable {
    /// Two identifiers of the same entity type are equal when their text is equal.
    public static func == (lhs: EntityID<Entity>, rhs: EntityID<Entity>) -> Bool {
        lhs.rawValue == rhs.rawValue
    }

    /// Hashes the identifier text so equal identifiers hash equally.
    public func hash(into hasher: inout Hasher) {
        hasher.combine(rawValue)
    }
}

extension EntityID: Codable {
    /// Decodes an identifier from a single string.
    public init(from decoder: any Decoder) throws {
        let container = try decoder.singleValueContainer()
        self.init(rawValue: try container.decode(String.self))
    }

    /// Encodes an identifier as a single string.
    public func encode(to encoder: any Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(rawValue)
    }
}

/// The identifier of an ingredient.
public typealias IngredientID = EntityID<Ingredient>

/// The identifier of a recipe.
public typealias RecipeID = EntityID<Recipe>

/// The identifier of a recipe ingredient line.
public typealias RecipeIngredientID = EntityID<RecipeIngredient>

/// The identifier of a meal plan entry.
public typealias MealPlanEntryID = EntityID<MealPlanEntry>

/// The identifier of a pantry adjustment.
public typealias PantryAdjustmentID = EntityID<PantryAdjustment>

/// The identifier of a nutrition target.
public typealias NutritionTargetID = EntityID<NutritionTarget>

/// The identifier of a shopping list item.
public typealias ShoppingListItemID = EntityID<ShoppingListItem>

/// The identifier of a person.
public typealias PersonID = EntityID<Person>
