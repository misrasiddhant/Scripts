import CompanionDomain
@testable import CompanionPersistence
import CompanionTestSupport

/// Kitchen domain values for persistence tests.
///
/// "Full" values set every optional field, "minimal" ones leave every optional field nil, and together they cover
/// every enum case that the stored text must keep.
enum KitchenSamples {
    // MARK: Ingredients

    /// A tracked herb with aliases that would break a separator-joined list, nutrition, density and a mass pack.
    static let coriander = Ingredient(
        id: IngredientID(rawValue: "ingredient-coriander"),
        name: "Coriander",
        aliases: [
            "dhania", "coriander leaves", "comma, inside", "line\nbreak", "\"quoted\"", "pipe | bar", "धनिया", "",
        ],
        category: .produce,
        storage: .fridge,
        isTracked: true,
        nutritionPer100g: NutritionPer100g(caloriesKilocalories: 23, proteinGrams: 2.1, carbsGrams: 3.7, fatGrams: 0.5),
        densityGramsPerMillilitre: 0.25,
        typicalPackSize: .mass(MassQuantity(grams: 50))
    )

    /// An untracked staple with no aliases, nutrition or density.
    static let salt = KitchenBuilders.ingredient(
        id: "ingredient-salt",
        name: "Salt",
        category: .staples,
        storage: .cupboard,
        isTracked: false,
        typicalPackSize: .mass(MassQuantity(kilograms: 1))
    )

    /// An oil sold by volume.
    static let oil = KitchenBuilders.ingredient(
        id: "ingredient-oil",
        name: "Sunflower oil",
        category: .oils,
        storage: .cupboard,
        isTracked: false,
        densityGramsPerMillilitre: 0.92,
        typicalPackSize: .volume(VolumeQuantity(litres: 1))
    )

    /// Eggs, counted and kept in the fridge.
    static let eggs = KitchenBuilders.ingredient(
        id: "ingredient-eggs",
        name: "Eggs",
        aliases: ["egg"],
        category: .dairy,
        storage: .fridge,
        typicalPackSize: .count(CountQuantity(count: 6))
    )

    /// Frozen peas.
    static let peas = KitchenBuilders.ingredient(
        id: "ingredient-peas", name: "Peas", category: .produce, storage: .freezer,
        typicalPackSize: .mass(MassQuantity(grams: 907.185)))

    /// Every sample ingredient.
    static let ingredients: [Ingredient] = [coriander, salt, oil, eggs, peas]

    // MARK: Recipes

    /// A recipe with every field set; steps contain separators, quotes and new lines.
    static let dal = Recipe(
        id: RecipeID(rawValue: "recipe-dal"),
        title: "Tadka dal",
        cuisine: .indian,
        baseServings: 4,
        steps: ["Rinse the lentils, twice.", "Boil for 20 minutes;\nskim the foam.", "Add the \"tadka\" | serve."],
        sourceURL: "https://example.com/recipes/dal?serves=4&spice=medium",
        prepMinutes: 45,
        tags: ["vegetarian", "quick, weeknight"]
    )

    /// A recipe with no steps, source or tags.
    static let pasta = Recipe(
        id: RecipeID(rawValue: "recipe-pasta"),
        title: "Pasta",
        cuisine: .italian,
        baseServings: 2,
        steps: [],
        sourceURL: nil,
        prepMinutes: 0,
        tags: []
    )

    /// An American recipe.
    static let pancakes = KitchenBuilders.recipe(id: "recipe-pancakes", title: "Pancakes", cuisine: .american)

    /// Every sample recipe.
    static let recipes: [Recipe] = [dal, pasta, pancakes]

    // MARK: Recipe ingredient lines

    /// An estimated mass line with a preparation note.
    static let corianderInDal = RecipeIngredient(
        id: RecipeIngredientID(rawValue: "line-dal-coriander"),
        recipe: dal.id,
        ingredient: coriander.id,
        quantity: .mass(MassQuantity(grams: 10)),
        isEstimated: true,
        preparationNote: "finely chopped"
    )

    /// A volume line with no note.
    static let oilInDal = RecipeIngredient(
        id: RecipeIngredientID(rawValue: "line-dal-oil"),
        recipe: dal.id,
        ingredient: oil.id,
        quantity: .volume(VolumeQuantity(millilitres: 15)),
        isEstimated: false,
        preparationNote: nil
    )

    /// A counted line with a fractional count.
    static let eggsInPancakes = RecipeIngredient(
        id: RecipeIngredientID(rawValue: "line-pancakes-eggs"),
        recipe: pancakes.id,
        ingredient: eggs.id,
        quantity: .count(CountQuantity(count: 1.5)),
        isEstimated: false,
        preparationNote: "beaten"
    )

    /// Every sample recipe line.
    static let recipeLines: [RecipeIngredient] = [corianderInDal, oilInDal, eggsInPancakes]

    // MARK: Meal plan entries

    /// A planned dinner of dal cooked fresh.
    static let dalDinner = KitchenBuilders.mealPlanEntry(
        id: "entry-dal-dinner", date: KitchenBuilders.day(2026, 3, 2), slot: .dinner, recipe: "recipe-dal",
        servings: 4, kind: .cooked, sourceEntry: nil, status: .cooked)

    /// The next day's lunch, reheated from the dal dinner.
    static let dalLeftoverLunch = KitchenBuilders.mealPlanEntry(
        id: "entry-dal-lunch", date: KitchenBuilders.day(2026, 3, 3), slot: .lunch, recipe: "recipe-dal",
        servings: 2, kind: .leftover, sourceEntry: "entry-dal-dinner", status: .planned)

    /// A skipped dinner before 1970, so the stored day number is negative.
    static let skippedOldDinner = KitchenBuilders.mealPlanEntry(
        id: "entry-old", date: KitchenBuilders.day(1969, 12, 31), slot: .dinner, recipe: "recipe-pasta",
        servings: 2, kind: .cooked, sourceEntry: nil, status: .skipped)

    /// Every sample meal plan entry.
    static let mealPlanEntries: [MealPlanEntry] = [dalDinner, dalLeftoverLunch, skippedOldDinner]

    // MARK: Pantry adjustments

    /// A negative mass change caused by cooking the dal dinner, at a fractional second.
    static let cookedDeduction = PantryAdjustment(
        id: PantryAdjustmentID(rawValue: "adjustment-cooked"),
        ingredient: coriander.id,
        change: .mass(MassQuantity(grams: -10)),
        reason: .cooked,
        mealPlanEntry: dalDinner.id,
        createdAt: Timestamp(secondsSince1970: 1_772_470_800.125)
    )

    /// A bought volume with no meal.
    static let boughtOil = PantryAdjustment(
        id: PantryAdjustmentID(rawValue: "adjustment-bought"),
        ingredient: oil.id,
        change: .volume(VolumeQuantity(millilitres: 1000)),
        reason: .bought,
        mealPlanEntry: nil,
        createdAt: Timestamp(secondsSince1970: 1_772_000_000)
    )

    /// The remaining reasons, on counts.
    static let otherAdjustments: [PantryAdjustment] = [
        AdjustmentReason.manual, AdjustmentReason.outOfStock, AdjustmentReason.expired,
    ].map { reason in
        PantryAdjustment(
            id: PantryAdjustmentID(rawValue: "adjustment-\(reason.rawValue)"),
            ingredient: KitchenSamples.eggs.id,
            change: .count(CountQuantity(count: -2)),
            reason: reason,
            mealPlanEntry: nil,
            createdAt: Timestamp(secondsSince1970: -86_400.5)
        )
    }

    /// Every sample adjustment.
    static let pantryAdjustments: [PantryAdjustment] = [cookedDeduction, boughtOil] + otherAdjustments

    // MARK: Nutrition targets and people

    /// The default target for Asha.
    static let ashaDefaultTarget = NutritionTarget.defaultTarget(
        id: NutritionTargetID(rawValue: "target-asha-default"), person: PersonID(rawValue: "person-asha"))

    /// A target Ravi set himself.
    static let raviTarget = NutritionTarget(
        id: NutritionTargetID(rawValue: "target-ravi"),
        person: PersonID(rawValue: "person-ravi"),
        calories: 2400,
        proteinPercent: 30,
        carbsPercent: 40,
        fatPercent: 30,
        isDefault: false
    )

    /// Every sample target.
    static let nutritionTargets: [NutritionTarget] = [ashaDefaultTarget, raviTarget]

    /// A household member with the default target.
    static let asha = KitchenBuilders.person(
        id: "person-asha", name: "Asha", isHouseholdMember: true, nutritionTarget: ashaDefaultTarget)

    /// A household member with his own target.
    static let ravi = KitchenBuilders.person(
        id: "person-ravi", name: "Ravi", isHouseholdMember: true, nutritionTarget: raviTarget)

    /// A guest with no target.
    static let guest = KitchenBuilders.person(
        id: "person-guest", name: "Guest", isHouseholdMember: false, nutritionTarget: nil)

    /// Every sample person.
    static let people: [Person] = [asha, ravi, guest]

    // MARK: Shopping list items

    /// An open item the app added, not yet in Reminders.
    static let openCoriander = ShoppingListItem(
        id: ShoppingListItemID(rawValue: "shopping-coriander"),
        ingredient: coriander.id,
        quantity: .mass(MassQuantity(grams: 50)),
        reminderIdentifier: nil,
        state: .open,
        origin: .app
    )

    /// A bought item the user added, synced to Reminders.
    static let boughtEggs = ShoppingListItem(
        id: ShoppingListItemID(rawValue: "shopping-eggs"),
        ingredient: eggs.id,
        quantity: .count(CountQuantity(count: 12)),
        reminderIdentifier: "reminder-0001",
        state: .bought,
        origin: .manual
    )

    /// An open volume item.
    static let openOil = ShoppingListItem(
        id: ShoppingListItemID(rawValue: "shopping-oil"),
        ingredient: oil.id,
        quantity: .volume(VolumeQuantity(millilitres: 500)),
        reminderIdentifier: "reminder-0002",
        state: .open,
        origin: .manual
    )

    /// Every sample shopping list item.
    static let shoppingListItems: [ShoppingListItem] = [openCoriander, boughtEggs, openOil]

    // MARK: Pantry items

    /// A counted perishable.
    static let countedCoriander = PantryItemSnapshot(
        ingredient: coriander.id, lastCountedAt: Timestamp(secondsSince1970: 1_772_470_000.5))

    /// A perishable that has never been counted.
    static let uncountedEggs = PantryItemSnapshot(ingredient: eggs.id, lastCountedAt: nil)

    /// Every sample pantry item.
    static let pantryItems: [PantryItemSnapshot] = [countedCoriander, uncountedEggs]
}
