import CompanionDomain
@testable import CompanionPersistence
import SwiftData
import Testing

/// Relationships resolved from stored identifiers survive a save and point both ways.
///
/// Runs on the main actor (see `InMemoryKitchenStore`).
@MainActor
@Suite("Kitchen record relationships")
struct KitchenRelationshipTests {
    @Test("A recipe ingredient line points at its recipe and its ingredient, and both point back")
    func recipeLinePointsAtRecipeAndIngredient() throws {
        try InMemoryKitchenStore.run { container in
            let writer = ModelContext(container)
            writer.insert(RecipeRecord(from: KitchenSamples.dal))
            writer.insert(IngredientRecord(from: KitchenSamples.coriander))
            let line = RecipeIngredientRecord(from: KitchenSamples.corianderInDal)
            writer.insert(line)
            try line.resolveRelationships(in: writer)
            try writer.save()

            let reader = ModelContext(container)
            let lines = try reader.fetch(FetchDescriptor<RecipeIngredientRecord>())
            let stored = try #require(lines.first)
            #expect(lines.count == 1)
            #expect(stored.recipe?.identifier == KitchenSamples.dal.id.rawValue)
            #expect(stored.ingredient?.identifier == KitchenSamples.coriander.id.rawValue)

            let recipe = try #require(
                try RecipeRecord.first(withIdentifier: KitchenSamples.dal.id.rawValue, in: reader))
            #expect(recipe.ingredientLines?.map(\.identifier) == [KitchenSamples.corianderInDal.id.rawValue])
            let ingredient = try #require(
                try IngredientRecord.first(withIdentifier: KitchenSamples.coriander.id.rawValue, in: reader))
            #expect(ingredient.recipeLines?.map(\.identifier) == [KitchenSamples.corianderInDal.id.rawValue])
        }
    }

    @Test("A leftover lunch points at the dinner it came from, and the dinner lists it")
    func leftoverPointsAtSourceDinner() throws {
        try InMemoryKitchenStore.run { container in
            let writer = ModelContext(container)
            writer.insert(RecipeRecord(from: KitchenSamples.dal))
            let dinner = MealPlanEntryRecord(from: KitchenSamples.dalDinner)
            let lunch = MealPlanEntryRecord(from: KitchenSamples.dalLeftoverLunch)
            writer.insert(dinner)
            writer.insert(lunch)
            try dinner.resolveRelationships(in: writer)
            try lunch.resolveRelationships(in: writer)
            try writer.save()

            let reader = ModelContext(container)
            let storedLunch = try #require(
                try MealPlanEntryRecord.first(withIdentifier: KitchenSamples.dalLeftoverLunch.id.rawValue, in: reader))
            let storedDinner = try #require(
                try MealPlanEntryRecord.first(withIdentifier: KitchenSamples.dalDinner.id.rawValue, in: reader))
            #expect(storedLunch.sourceEntry?.identifier == KitchenSamples.dalDinner.id.rawValue)
            #expect(storedLunch.recipe?.identifier == KitchenSamples.dal.id.rawValue)
            #expect(storedDinner.sourceEntry == nil)
            #expect(storedDinner.leftoverEntries?.map(\.identifier) == [KitchenSamples.dalLeftoverLunch.id.rawValue])
            #expect(storedLunch.toDomain() == KitchenSamples.dalLeftoverLunch)
            #expect(storedDinner.toDomain() == KitchenSamples.dalDinner)
        }
    }

    @Test("A pantry adjustment points at its ingredient and the meal that caused it")
    func adjustmentPointsAtIngredientAndMeal() throws {
        try InMemoryKitchenStore.run { container in
            let writer = ModelContext(container)
            writer.insert(IngredientRecord(from: KitchenSamples.coriander))
            writer.insert(MealPlanEntryRecord(from: KitchenSamples.dalDinner))
            let adjustment = PantryAdjustmentRecord(from: KitchenSamples.cookedDeduction)
            writer.insert(adjustment)
            try adjustment.resolveRelationships(in: writer)
            try writer.save()

            let reader = ModelContext(container)
            let stored = try #require(try reader.fetch(FetchDescriptor<PantryAdjustmentRecord>()).first)
            #expect(stored.ingredient?.identifier == KitchenSamples.coriander.id.rawValue)
            #expect(stored.mealPlanEntry?.identifier == KitchenSamples.dalDinner.id.rawValue)
            #expect(stored.ingredient?.pantryAdjustments?.count == 1)
            #expect(stored.mealPlanEntry?.pantryAdjustments?.count == 1)
        }
    }

    @Test("A shopping list item and a pantry item point at their ingredient")
    func shoppingAndPantryItemsPointAtIngredient() throws {
        try InMemoryKitchenStore.run { container in
            let writer = ModelContext(container)
            writer.insert(IngredientRecord(from: KitchenSamples.coriander))
            let shopping = ShoppingListItemRecord(from: KitchenSamples.openCoriander)
            let pantry = PantryItemRecord(from: KitchenSamples.countedCoriander)
            writer.insert(shopping)
            writer.insert(pantry)
            try shopping.resolveRelationships(in: writer)
            try pantry.resolveRelationships(in: writer)
            try writer.save()

            let reader = ModelContext(container)
            let ingredient = try #require(
                try IngredientRecord.first(withIdentifier: KitchenSamples.coriander.id.rawValue, in: reader))
            #expect(ingredient.shoppingListItems?.map(\.identifier) == [KitchenSamples.openCoriander.id.rawValue])
            #expect(ingredient.pantryItems?.count == 1)
            #expect(ingredient.pantryItems?.first?.toDomain() == KitchenSamples.countedCoriander)
        }
    }

    @Test("A nutrition target saved on its own links to its person")
    func targetLinksToPerson() throws {
        let guestTarget = NutritionTarget.defaultTarget(
            id: NutritionTargetID(rawValue: "target-guest"), person: KitchenSamples.guest.id)
        try InMemoryKitchenStore.run { container in
            let writer = ModelContext(container)
            writer.insert(PersonRecord(from: KitchenSamples.guest))
            let target = NutritionTargetRecord(from: guestTarget)
            writer.insert(target)
            try target.resolveRelationships(in: writer)
            try writer.save()

            let reader = ModelContext(container)
            let person = try #require(
                try PersonRecord.first(withIdentifier: KitchenSamples.guest.id.rawValue, in: reader))
            #expect(person.nutritionTarget?.identifier == guestTarget.id.rawValue)
            #expect(person.toDomain().nutritionTarget == guestTarget)
        }
    }

    @Test("A line that is not resolved yet still maps from its stored identifiers")
    func unresolvedLineStillMaps() throws {
        try InMemoryKitchenStore.run { container in
            let writer = ModelContext(container)
            let line = RecipeIngredientRecord(from: KitchenSamples.oilInDal)
            writer.insert(line)
            try line.resolveRelationships(in: writer)
            try writer.save()

            #expect(line.recipe == nil)
            #expect(line.ingredient == nil)
            #expect(line.toDomain() == KitchenSamples.oilInDal)
        }
    }

    @Test("Pointing a line at another recipe drops the old link until it is resolved again")
    func changingRecipeRelinks() throws {
        let movedLine = RecipeIngredient(
            id: KitchenSamples.oilInDal.id,
            recipe: KitchenSamples.pasta.id,
            ingredient: KitchenSamples.oilInDal.ingredient,
            quantity: KitchenSamples.oilInDal.quantity,
            isEstimated: KitchenSamples.oilInDal.isEstimated,
            preparationNote: KitchenSamples.oilInDal.preparationNote
        )
        try InMemoryKitchenStore.run { container in
            let context = ModelContext(container)
            context.insert(RecipeRecord(from: KitchenSamples.dal))
            context.insert(RecipeRecord(from: KitchenSamples.pasta))
            let line = RecipeIngredientRecord(from: KitchenSamples.oilInDal)
            context.insert(line)
            try line.resolveRelationships(in: context)
            #expect(line.recipe?.identifier == KitchenSamples.dal.id.rawValue)

            line.update(from: movedLine)
            #expect(line.recipe == nil)
            try line.resolveRelationships(in: context)
            #expect(line.recipe?.identifier == KitchenSamples.pasta.id.rawValue)
            try context.save()
            #expect(line.toDomain() == movedLine)
        }
    }
}
