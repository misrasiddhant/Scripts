@testable import CompanionDomain
import Testing

@Suite("Kitchen entities")
struct KitchenEntityTests {
    private let coriander = Ingredient(
        id: IngredientID(rawValue: "i-coriander"),
        name: "coriander",
        aliases: ["dhania", "coriander leaves"],
        category: .produce,
        storage: .fridge,
        isTracked: true,
        nutritionPer100g: NutritionPer100g(caloriesKilocalories: 23, proteinGrams: 2.1, carbsGrams: 3.7, fatGrams: 0.5),
        densityGramsPerMillilitre: nil,
        typicalPackSize: .mass(MassQuantity(grams: 50))
    )

    private func entry(
        id: String, kind: MealKind, sourceEntry: MealPlanEntryID?
    ) -> MealPlanEntry {
        MealPlanEntry(
            id: MealPlanEntryID(rawValue: id),
            date: CalendarDay(year: 2026, month: 12, day: 7) ?? CalendarDay(daysSinceEpoch: 0),
            slot: .dinner,
            recipe: RecipeID(rawValue: "r1"),
            servings: 4,
            kind: kind,
            sourceEntry: sourceEntry,
            status: .planned
        )
    }

    @Test("The household size defaults to two people")
    func householdSize() {
        #expect(KitchenConstants.defaultHouseholdSize == 2)
    }

    @Test("The shopping horizon is seven days")
    func shoppingHorizon() {
        #expect(KitchenConstants.shoppingHorizonDays == 7)
    }

    @Test("A pinch is half a gram and a handful of herbs is ten grams")
    func measureConstants() {
        #expect(KitchenConstants.pinchInGrams == 0.5)
        #expect(KitchenConstants.handfulOfHerbsInGrams == 10)
    }

    @Test("A dinner with leftovers cooks for twice the household")
    func leftoverMultiplier() {
        #expect(KitchenConstants.leftoverServingsMultiplier == 2)
        #expect(
            KitchenConstants.defaultHouseholdSize * KitchenConstants.leftoverServingsMultiplier == 4)
    }

    @Test("The default calorie target is 2000 kilocalories")
    func calorieTarget() {
        #expect(KitchenConstants.defaultCalorieTarget == 2000)
    }

    @Test("The default macro percentages add up to 100")
    func defaultMacrosSumToHundred() {
        let target = NutritionTarget.defaultTarget(
            id: NutritionTargetID(rawValue: "t1"), person: PersonID(rawValue: "p1"))
        #expect(target.totalPercent == 100)
        #expect(target.carbsPercent == 50)
        #expect(target.proteinPercent == 20)
        #expect(target.fatPercent == 30)
        #expect(target.calories == 2000)
        #expect(target.isDefault)
    }

    @Test("A custom target is not marked as the default")
    func customTarget() {
        let target = NutritionTarget(
            id: NutritionTargetID(rawValue: "t2"), person: PersonID(rawValue: "p1"),
            calories: 1800, proteinPercent: 25, carbsPercent: 45, fatPercent: 30, isDefault: false)
        #expect(!target.isDefault)
        #expect(target.totalPercent == 100)
    }

    @Test("A leftover entry reports isLeftover and a cooked entry does not")
    func leftoverFlag() {
        let dinner = entry(id: "m1", kind: .cooked, sourceEntry: nil)
        let lunch = entry(id: "m2", kind: .leftover, sourceEntry: dinner.id)
        #expect(!dinner.isLeftover)
        #expect(lunch.isLeftover)
        #expect(lunch.sourceEntry == dinner.id)
    }

    @Test("Whether an ingredient is tracked is exactly what the caller passed")
    func trackedIsExplicit() {
        let salt = Ingredient(
            id: IngredientID(rawValue: "i-salt"), name: "salt", aliases: [], category: .staples,
            storage: .cupboard, isTracked: false, nutritionPer100g: nil, densityGramsPerMillilitre: nil,
            typicalPackSize: .mass(MassQuantity(kilograms: 1)))
        #expect(!salt.isTracked)
        #expect(coriander.isTracked)
    }

    @Test("Two names are aliases of the one coriander ingredient")
    func aliases() {
        #expect(coriander.aliases.contains("dhania"))
        #expect(coriander.aliases.contains("coriander leaves"))
    }

    @Test("Equal ingredients are equal and hash to one set entry")
    func ingredientEquality() {
        let copy = coriander
        #expect(copy == coriander)
        #expect(Set([coriander, copy]).count == 1)
    }

    @Test("A recipe ingredient can hold a mass, a volume or a count")
    func anyFamily() {
        let quantities: [AnyQuantity] = [
            .mass(MassQuantity(grams: 10)), .volume(VolumeQuantity(millilitres: 5)), .count(CountQuantity(count: 2)),
        ]
        #expect(quantities.map { $0.family } == [.mass, .volume, .count])
        let line = RecipeIngredient(
            id: RecipeIngredientID(rawValue: "ri1"), recipe: RecipeID(rawValue: "r1"),
            ingredient: coriander.id, quantity: quantities[2], isEstimated: true, preparationNote: nil)
        #expect(line.quantity.family == .count)
        #expect(line.isEstimated)
    }

    @Test("Adding amounts of the same family sums them and different families return nil")
    func addingFamilies() {
        let sum = AnyQuantity.mass(MassQuantity(grams: 100)).adding(.mass(MassQuantity(grams: 50)))
        #expect(sum == .mass(MassQuantity(grams: 150)))
        #expect(AnyQuantity.mass(MassQuantity(grams: 1)).adding(.count(CountQuantity(count: 1))) == nil)
    }

    @Test("A negated amount flips its sign and keeps its family")
    func negation() {
        let change = AnyQuantity.volume(VolumeQuantity(millilitres: 200)).negated
        #expect(change == .volume(VolumeQuantity(millilitres: -200)))
    }

    @Test("A pantry adjustment keeps its signed change and optional meal")
    func pantryAdjustment() {
        let adjustment = PantryAdjustment(
            id: PantryAdjustmentID(rawValue: "a1"), ingredient: coriander.id,
            change: .mass(MassQuantity(grams: -20)), reason: .cooked, mealPlanEntry: nil,
            createdAt: Timestamp(secondsSince1970: 1_000))
        #expect(adjustment.change.baseAmount == -20)
        #expect(adjustment.mealPlanEntry == nil)
        #expect(adjustment.createdAt < Timestamp(secondsSince1970: 2_000))
    }

    @Test("A hand-added shopping item is told apart from an app item")
    func shoppingOrigin() {
        let manual = ShoppingListItem(
            id: ShoppingListItemID(rawValue: "s1"), ingredient: coriander.id,
            quantity: .count(CountQuantity(count: 1)), reminderIdentifier: nil, state: .open, origin: .manual)
        let fromApp = ShoppingListItem(
            id: ShoppingListItemID(rawValue: "s1"), ingredient: coriander.id,
            quantity: .count(CountQuantity(count: 1)), reminderIdentifier: nil, state: .open, origin: .app)
        #expect(manual != fromApp)
        #expect(manual.origin == .manual)
    }

    @Test("A person can exist without a nutrition target")
    func personWithoutTarget() {
        let person = Person(
            id: PersonID(rawValue: "p1"), name: "Asha", isHouseholdMember: true, nutritionTarget: nil)
        #expect(person.nutritionTarget == nil)
        #expect(person.isHouseholdMember)
    }

    @Test("A recipe keeps its source address as text")
    func recipeSource() {
        let recipe = Recipe(
            id: RecipeID(rawValue: "r1"), title: "Dal", cuisine: .indian, baseServings: 2,
            steps: ["Simmer the lentils."], sourceURL: nil, prepMinutes: 15, tags: ["quick"])
        #expect(recipe.sourceURL == nil)
        #expect(recipe.baseServings == 2)
    }
}
