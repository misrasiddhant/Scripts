import CompanionDomain
@testable import CompanionPersistence
import SwiftData
import Testing

/// Every kitchen entity goes domain value, record, insert, save, fetch in a fresh context, domain value, and comes
/// back equal.
///
/// Runs on the main actor (see `InMemoryKitchenStore`).
@MainActor
@Suite("Kitchen records round-trip")
struct KitchenRecordRoundTripTests {
    @Test("An ingredient comes back from the store unchanged", arguments: KitchenSamples.ingredients)
    func ingredientRoundTrip(ingredient: Ingredient) throws {
        let fetched = try InMemoryKitchenStore.roundTrip(ingredient, as: IngredientRecord.self)
        #expect(fetched == [ingredient])
    }

    @Test("A recipe comes back from the store unchanged", arguments: KitchenSamples.recipes)
    func recipeRoundTrip(recipe: Recipe) throws {
        let fetched = try InMemoryKitchenStore.roundTrip(recipe, as: RecipeRecord.self)
        #expect(fetched == [recipe])
    }

    @Test("A recipe ingredient line comes back from the store unchanged", arguments: KitchenSamples.recipeLines)
    func recipeIngredientRoundTrip(line: RecipeIngredient) throws {
        let fetched = try InMemoryKitchenStore.roundTrip(line, as: RecipeIngredientRecord.self)
        #expect(fetched == [line])
    }

    @Test("A meal plan entry comes back from the store unchanged", arguments: KitchenSamples.mealPlanEntries)
    func mealPlanEntryRoundTrip(entry: MealPlanEntry) throws {
        let fetched = try InMemoryKitchenStore.roundTrip(entry, as: MealPlanEntryRecord.self)
        #expect(fetched == [entry])
    }

    @Test("A pantry adjustment comes back from the store unchanged", arguments: KitchenSamples.pantryAdjustments)
    func pantryAdjustmentRoundTrip(adjustment: PantryAdjustment) throws {
        let fetched = try InMemoryKitchenStore.roundTrip(adjustment, as: PantryAdjustmentRecord.self)
        #expect(fetched == [adjustment])
    }

    @Test("A nutrition target comes back from the store unchanged", arguments: KitchenSamples.nutritionTargets)
    func nutritionTargetRoundTrip(target: NutritionTarget) throws {
        let fetched = try InMemoryKitchenStore.roundTrip(target, as: NutritionTargetRecord.self)
        #expect(fetched == [target])
    }

    @Test("A shopping list item comes back from the store unchanged", arguments: KitchenSamples.shoppingListItems)
    func shoppingListItemRoundTrip(item: ShoppingListItem) throws {
        let fetched = try InMemoryKitchenStore.roundTrip(item, as: ShoppingListItemRecord.self)
        #expect(fetched == [item])
    }

    @Test("A pantry item comes back from the store unchanged", arguments: KitchenSamples.pantryItems)
    func pantryItemRoundTrip(item: PantryItemSnapshot) throws {
        let fetched = try InMemoryKitchenStore.roundTrip(item, as: PantryItemRecord.self)
        #expect(fetched == [item])
    }

    @Test(
        "A person inserted first and then filled in comes back with their nutrition target",
        arguments: KitchenSamples.people
    )
    func personRoundTrip(person: Person) throws {
        try InMemoryKitchenStore.run { container in
            let writer = ModelContext(container)
            let record = PersonRecord()
            writer.insert(record)
            record.update(from: person)
            try writer.save()

            let reader = ModelContext(container)
            let fetched = try reader.fetch(FetchDescriptor<PersonRecord>()).map { stored in stored.toDomain() }
            #expect(fetched == [person])
            let targetCount = try reader.fetchCount(FetchDescriptor<NutritionTargetRecord>())
            #expect(targetCount == (person.nutritionTarget == nil ? 0 : 1))
        }
    }

    @Test("A person built in one step and then inserted also stores their nutrition target")
    func personBuiltInOneStep() throws {
        let fetched = try InMemoryKitchenStore.roundTrip(KitchenSamples.ravi, as: PersonRecord.self)
        #expect(fetched == [KitchenSamples.ravi])
    }

    @Test("Updating a stored ingredient replaces every field")
    func updatingIngredientReplacesEveryField() throws {
        try InMemoryKitchenStore.run { container in
            let writer = ModelContext(container)
            let record = IngredientRecord(from: KitchenSamples.salt)
            writer.insert(record)
            try writer.save()
            record.update(from: KitchenSamples.coriander)
            try writer.save()

            let reader = ModelContext(container)
            let fetched = try reader.fetch(FetchDescriptor<IngredientRecord>()).map { stored in stored.toDomain() }
            #expect(fetched == [KitchenSamples.coriander])
        }
    }

    @Test("Removing a person's nutrition target deletes its stored record")
    func removingTargetDeletesRecord() throws {
        let withoutTarget = Person(
            id: KitchenSamples.ravi.id, name: KitchenSamples.ravi.name, isHouseholdMember: true, nutritionTarget: nil)
        try InMemoryKitchenStore.run { container in
            let writer = ModelContext(container)
            let record = PersonRecord()
            writer.insert(record)
            record.update(from: KitchenSamples.ravi)
            try writer.save()
            record.update(from: withoutTarget)
            try writer.save()

            let reader = ModelContext(container)
            let fetched = try reader.fetch(FetchDescriptor<PersonRecord>()).map { stored in stored.toDomain() }
            #expect(fetched == [withoutTarget])
            #expect(try reader.fetchCount(FetchDescriptor<NutritionTargetRecord>()) == 0)
        }
    }

    @Test("A new store holds no kitchen records")
    func emptyStoreFetchesNothing() throws {
        try InMemoryKitchenStore.run { container in
            let context = ModelContext(container)
            #expect(try context.fetch(FetchDescriptor<IngredientRecord>()).isEmpty)
            #expect(try context.fetch(FetchDescriptor<RecipeRecord>()).isEmpty)
            #expect(try context.fetch(FetchDescriptor<RecipeIngredientRecord>()).isEmpty)
            #expect(try context.fetch(FetchDescriptor<MealPlanEntryRecord>()).isEmpty)
            #expect(try context.fetch(FetchDescriptor<PantryAdjustmentRecord>()).isEmpty)
            #expect(try context.fetch(FetchDescriptor<NutritionTargetRecord>()).isEmpty)
            #expect(try context.fetch(FetchDescriptor<PersonRecord>()).isEmpty)
            #expect(try context.fetch(FetchDescriptor<ShoppingListItemRecord>()).isEmpty)
            #expect(try context.fetch(FetchDescriptor<PantryItemRecord>()).isEmpty)
            let missing = try IngredientRecord.first(withIdentifier: KitchenSamples.coriander.id.rawValue, in: context)
            #expect(missing == nil)
        }
    }

    @Test("A record with only default values maps to the documented fallback cases")
    func defaultRecordsMapToFallbacks() throws {
        try InMemoryKitchenStore.run { _ in
            let ingredient = IngredientRecord().toDomain()
            #expect(ingredient.category == StoredEnumFallback.category)
            #expect(ingredient.storage == StoredEnumFallback.storage)
            #expect(ingredient.aliases.isEmpty)
            #expect(ingredient.nutritionPer100g == nil)
            #expect(ingredient.typicalPackSize.family == StoredQuantity.fallbackFamily)

            let recipe = RecipeRecord().toDomain()
            #expect(recipe.cuisine == StoredEnumFallback.cuisine)
            #expect(recipe.steps.isEmpty)
            #expect(recipe.tags.isEmpty)

            let entry = MealPlanEntryRecord().toDomain()
            #expect(entry.slot == StoredEnumFallback.slot)
            #expect(entry.kind == StoredEnumFallback.kind)
            #expect(entry.status == StoredEnumFallback.status)
            #expect(entry.date == CalendarDay(daysSinceEpoch: 0))

            let adjustment = PantryAdjustmentRecord().toDomain()
            #expect(adjustment.reason == StoredEnumFallback.reason)
            #expect(adjustment.change.family == StoredQuantity.fallbackFamily)

            let item = ShoppingListItemRecord().toDomain()
            #expect(item.state == StoredEnumFallback.shoppingState)
            #expect(item.origin == StoredEnumFallback.shoppingOrigin)
            #expect(item.quantity.family == StoredQuantity.fallbackFamily)
            #expect(RecipeIngredientRecord().toDomain().quantity.family == StoredQuantity.fallbackFamily)
        }
    }

    @Test("Stored text from a newer app version falls back instead of failing")
    func unknownStoredTextFallsBack() throws {
        try InMemoryKitchenStore.run { _ in
            let record = IngredientRecord(from: KitchenSamples.coriander)
            record.categoryRaw = "future-category"
            record.storageRaw = "future-storage"
            record.typicalPackSizeFamilyRaw = "future-family"
            record.aliasesEncoded = "not json"
            let ingredient = record.toDomain()
            #expect(ingredient.category == StoredEnumFallback.category)
            #expect(ingredient.storage == StoredEnumFallback.storage)
            #expect(ingredient.typicalPackSize == .count(CountQuantity(count: 50)))
            #expect(ingredient.aliases.isEmpty)
        }
    }
}
