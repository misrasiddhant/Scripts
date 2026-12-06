import CompanionDomain
@testable import CompanionTestSupport
import Testing

@Suite("KitchenBuilders")
struct KitchenBuildersTests {
    @Test("The default ingredient is a tracked fridge vegetable")
    func defaultIngredient() {
        let value = KitchenBuilders.ingredient()
        #expect(value.name == "Tomato")
        #expect(value.isTracked)
        #expect(value.storage == .fridge)
    }

    @Test("Ingredient overrides replace only what is given")
    func ingredientOverride() {
        let value = KitchenBuilders.ingredient(id: "salt", name: "Salt", isTracked: false)
        #expect(value.id == IngredientID(rawValue: "salt"))
        #expect(value.name == "Salt")
        #expect(!value.isTracked)
        #expect(value.category == .produce)
    }

    @Test("The default recipe makes two servings")
    func defaultRecipe() {
        let value = KitchenBuilders.recipe()
        #expect(value.baseServings == 2)
        #expect(value.steps.count == 2)
        #expect(value.id == RecipeID(rawValue: "recipe-1"))
    }

    @Test("The default meal plan entry is a planned dinner that is not a leftover")
    func defaultEntry() {
        let value = KitchenBuilders.mealPlanEntry()
        #expect(value.slot == .dinner)
        #expect(value.status == .planned)
        #expect(!value.isLeftover)
        #expect(value.sourceEntry == nil)
    }

    @Test("A leftover entry can point at its source dinner")
    func leftoverEntry() {
        let value = KitchenBuilders.mealPlanEntry(
            id: "lunch-1", slot: .lunch, kind: .leftover, sourceEntry: "entry-1")
        #expect(value.isLeftover)
        #expect(value.sourceEntry == MealPlanEntryID(rawValue: "entry-1"))
    }

    @Test("The default person is a household member without a target")
    func defaultPerson() {
        let value = KitchenBuilders.person()
        #expect(value.isHouseholdMember)
        #expect(value.nutritionTarget == nil)
    }

    @Test("The day builder makes the requested date")
    func dayBuilder() {
        let value = KitchenBuilders.day(2026, 3, 2)
        #expect(value.weekday == .monday)
    }
}
