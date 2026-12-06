/// A recipe with the cook's own notes as steps.
public struct Recipe: Sendable, Hashable, Codable {
    /// The stable identifier.
    public let id: RecipeID
    /// The recipe title.
    public let title: String
    /// The cuisine.
    public let cuisine: Cuisine
    /// How many servings the ingredient amounts make.
    public let baseServings: Int
    /// The cook's own notes, one per step.
    public let steps: [String]
    /// The web address of the source, kept as text because the domain cannot use `URL`.
    public let sourceURL: String?
    /// Preparation time in minutes.
    public let prepMinutes: Int
    /// Free tags such as "quick" or "vegetarian".
    public let tags: [String]

    /// Creates a recipe.
    public init(
        id: RecipeID,
        title: String,
        cuisine: Cuisine,
        baseServings: Int,
        steps: [String],
        sourceURL: String?,
        prepMinutes: Int,
        tags: [String]
    ) {
        self.id = id
        self.title = title
        self.cuisine = cuisine
        self.baseServings = baseServings
        self.steps = steps
        self.sourceURL = sourceURL
        self.prepMinutes = prepMinutes
        self.tags = tags
    }
}

/// One ingredient line of a recipe.
public struct RecipeIngredient: Sendable, Hashable, Codable {
    /// The stable identifier.
    public let id: RecipeIngredientID
    /// The recipe this line belongs to.
    public let recipe: RecipeID
    /// The ingredient used.
    public let ingredient: IngredientID
    /// The amount for the recipe's base servings.
    public let quantity: AnyQuantity
    /// Whether the app guessed the amount from wording such as "a handful".
    public let isEstimated: Bool
    /// A preparation note such as "finely chopped".
    public let preparationNote: String?

    /// Creates a recipe ingredient line.
    public init(
        id: RecipeIngredientID,
        recipe: RecipeID,
        ingredient: IngredientID,
        quantity: AnyQuantity,
        isEstimated: Bool,
        preparationNote: String?
    ) {
        self.id = id
        self.recipe = recipe
        self.ingredient = ingredient
        self.quantity = quantity
        self.isEstimated = isEstimated
        self.preparationNote = preparationNote
    }
}
