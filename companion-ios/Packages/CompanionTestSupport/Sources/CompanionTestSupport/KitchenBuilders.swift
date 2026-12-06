import CompanionDomain

/// Builders for kitchen entities with sensible defaults, so tests state only what they care about. For tests only.
public enum KitchenBuilders {
    /// A calendar day; stops the test with a message when the date does not exist.
    public static func day(_ year: Int, _ month: Int, _ day: Int) -> CalendarDay {
        guard let value = CalendarDay(year: year, month: month, day: day) else {
            preconditionFailure("Invalid test date \(year)-\(month)-\(day)")
        }
        return value
    }

    /// A local date and time; stops the test with a message when a part is out of range.
    public static func localTime(_ day: CalendarDay, hour: Int, minute: Int = 0, second: Int = 0) -> LocalDateTime {
        guard let value = LocalDateTime(day: day, hour: hour, minute: minute, second: second) else {
            preconditionFailure("Invalid test time \(hour):\(minute):\(second)")
        }
        return value
    }

    /// An ingredient; by default a tracked fridge vegetable sold in 500 g packs.
    public static func ingredient(
        id: String = "ingredient-1",
        name: String = "Tomato",
        aliases: [String] = [],
        category: IngredientCategory = .produce,
        storage: Storage = .fridge,
        isTracked: Bool = true,
        nutritionPer100g: NutritionPer100g? = nil,
        densityGramsPerMillilitre: Double? = nil,
        typicalPackSize: AnyQuantity = .mass(MassQuantity(grams: 500))
    ) -> Ingredient {
        Ingredient(
            id: IngredientID(rawValue: id),
            name: name,
            aliases: aliases,
            category: category,
            storage: storage,
            isTracked: isTracked,
            nutritionPer100g: nutritionPer100g,
            densityGramsPerMillilitre: densityGramsPerMillilitre,
            typicalPackSize: typicalPackSize
        )
    }

    /// A recipe; by default an Indian recipe for two with two steps.
    public static func recipe(
        id: String = "recipe-1",
        title: String = "Dal",
        cuisine: Cuisine = .indian,
        baseServings: Int = 2,
        steps: [String] = ["Boil the lentils.", "Add the tempering."],
        sourceURL: String? = nil,
        prepMinutes: Int = 30,
        tags: [String] = []
    ) -> Recipe {
        Recipe(
            id: RecipeID(rawValue: id),
            title: title,
            cuisine: cuisine,
            baseServings: baseServings,
            steps: steps,
            sourceURL: sourceURL,
            prepMinutes: prepMinutes,
            tags: tags
        )
    }

    /// A meal plan entry; by default a planned, freshly cooked dinner for two on 2026-03-02.
    public static func mealPlanEntry(
        id: String = "entry-1",
        date: CalendarDay = KitchenBuilders.day(2026, 3, 2),
        slot: MealSlot = .dinner,
        recipe: String = "recipe-1",
        servings: Int = 2,
        kind: MealKind = .cooked,
        sourceEntry: String? = nil,
        status: MealStatus = .planned
    ) -> MealPlanEntry {
        MealPlanEntry(
            id: MealPlanEntryID(rawValue: id),
            date: date,
            slot: slot,
            recipe: RecipeID(rawValue: recipe),
            servings: servings,
            kind: kind,
            sourceEntry: sourceEntry.map { value in MealPlanEntryID(rawValue: value) },
            status: status
        )
    }

    /// A person; by default a household member with no personal nutrition target.
    public static func person(
        id: String = "person-1",
        name: String = "Asha",
        isHouseholdMember: Bool = true,
        nutritionTarget: NutritionTarget? = nil
    ) -> Person {
        Person(
            id: PersonID(rawValue: id),
            name: name,
            isHouseholdMember: isHouseholdMember,
            nutritionTarget: nutritionTarget
        )
    }
}
