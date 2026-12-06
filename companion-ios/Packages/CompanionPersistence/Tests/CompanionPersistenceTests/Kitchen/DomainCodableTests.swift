import CompanionDomain
import Foundation
import Testing

/// JSON encoding and decoding of every kitchen domain type, deferred here from FND2 because the domain cannot use
/// Foundation.
///
/// Each value goes through `JSONEncoder` and `JSONDecoder` and must come back equal.
///
/// Values are wrapped in a keyed `Envelope`, so single-value encodings (identifiers, quantities) sit inside a JSON
/// object; two tests also check the top-level form of an identifier and a quantity.
@Suite("Domain types encode and decode as JSON")
struct DomainCodableTests {
    /// A keyed wrapper around one value.
    private struct Envelope<Value: Codable & Equatable>: Codable, Equatable {
        let value: Value
    }

    /// The value after encoding to JSON and decoding back, inside an envelope.
    private func roundTrip<Value: Codable & Equatable>(_ value: Value) throws -> Value {
        let data = try JSONEncoder().encode(Envelope(value: value))
        return try JSONDecoder().decode(Envelope<Value>.self, from: data).value
    }

    @Test("Every ingredient survives a JSON round trip", arguments: KitchenSamples.ingredients)
    func ingredient(value: Ingredient) throws {
        #expect(try roundTrip(value) == value)
    }

    @Test("Nutrition per 100 g survives a JSON round trip")
    func nutrition() throws {
        let value = NutritionPer100g(caloriesKilocalories: 116, proteinGrams: 9.02, carbsGrams: 20.13, fatGrams: 0.38)
        #expect(try roundTrip(value) == value)
    }

    @Test("Every recipe survives a JSON round trip", arguments: KitchenSamples.recipes)
    func recipe(value: Recipe) throws {
        #expect(try roundTrip(value) == value)
    }

    @Test("Every recipe ingredient line survives a JSON round trip", arguments: KitchenSamples.recipeLines)
    func recipeIngredient(value: RecipeIngredient) throws {
        #expect(try roundTrip(value) == value)
    }

    @Test("Every meal plan entry survives a JSON round trip", arguments: KitchenSamples.mealPlanEntries)
    func mealPlanEntry(value: MealPlanEntry) throws {
        #expect(try roundTrip(value) == value)
    }

    @Test("Every pantry adjustment survives a JSON round trip", arguments: KitchenSamples.pantryAdjustments)
    func pantryAdjustment(value: PantryAdjustment) throws {
        #expect(try roundTrip(value) == value)
    }

    @Test("Every nutrition target survives a JSON round trip", arguments: KitchenSamples.nutritionTargets)
    func nutritionTarget(value: NutritionTarget) throws {
        #expect(try roundTrip(value) == value)
    }

    @Test("Every person survives a JSON round trip", arguments: KitchenSamples.people)
    func person(value: Person) throws {
        #expect(try roundTrip(value) == value)
    }

    @Test("Every shopping list item survives a JSON round trip", arguments: KitchenSamples.shoppingListItems)
    func shoppingListItem(value: ShoppingListItem) throws {
        #expect(try roundTrip(value) == value)
    }

    @Test(
        "Every family of amount survives a JSON round trip",
        arguments: [
            AnyQuantity.mass(MassQuantity(grams: 500)),
            AnyQuantity.mass(MassQuantity(grams: -0.5)),
            AnyQuantity.volume(VolumeQuantity(millilitres: 15)),
            AnyQuantity.count(CountQuantity(count: 1.5)),
        ]
    )
    func anyQuantity(value: AnyQuantity) throws {
        #expect(try roundTrip(value) == value)
    }

    @Test("Typed quantities survive a JSON round trip")
    func typedQuantities() throws {
        let mass = MassQuantity(kilograms: 1.25)
        let volume = VolumeQuantity(litres: 0.33)
        let count = CountQuantity(count: 12)
        #expect(try roundTrip(mass) == mass)
        #expect(try roundTrip(volume) == volume)
        #expect(try roundTrip(count) == count)
    }

    @Test("A quantity encoded on its own as a top-level number decodes back")
    func quantityTopLevelForm() throws {
        let value = MassQuantity(grams: 250.75)
        let data = try JSONEncoder().encode(value)
        #expect(try JSONDecoder().decode(MassQuantity.self, from: data) == value)
    }

    @Test("Identifiers survive a JSON round trip and encode as bare strings")
    func entityIdentifiers() throws {
        let ingredient = IngredientID(rawValue: "ingredient-1")
        #expect(try roundTrip(ingredient) == ingredient)
        #expect(try roundTrip(RecipeID(rawValue: "recipe-1")) == RecipeID(rawValue: "recipe-1"))
        #expect(try roundTrip(PersonID(rawValue: "")) == PersonID(rawValue: ""))
        let data = try JSONEncoder().encode(ingredient)
        #expect(String(decoding: data, as: UTF8.self) == "\"ingredient-1\"")
        #expect(try JSONDecoder().decode(IngredientID.self, from: data) == ingredient)
    }

    @Test(
        "Calendar days survive a JSON round trip, before and after 1970",
        arguments: [-719_468, -1, 0, 20_514, 2_932_896]
    )
    func calendarDay(daysSinceEpoch: Int) throws {
        let value = CalendarDay(daysSinceEpoch: daysSinceEpoch)
        #expect(try roundTrip(value) == value)
    }

    @Test(
        "Timestamps survive a JSON round trip, including fractions and negatives",
        arguments: [-86_400.5, 0, 1_772_470_800.125, 4_102_444_800]
    )
    func timestamp(secondsSince1970: Double) throws {
        let value = Timestamp(secondsSince1970: secondsSince1970)
        #expect(try roundTrip(value) == value)
    }

    @Test("Every kitchen enum case survives a JSON round trip")
    func enums() throws {
        for value in Cuisine.allCases { #expect(try roundTrip(value) == value) }
        for value in Storage.allCases { #expect(try roundTrip(value) == value) }
        for value in IngredientCategory.allCases { #expect(try roundTrip(value) == value) }
        for value in MealSlot.allCases { #expect(try roundTrip(value) == value) }
        for value in MealKind.allCases { #expect(try roundTrip(value) == value) }
        for value in MealStatus.allCases { #expect(try roundTrip(value) == value) }
        for value in AdjustmentReason.allCases { #expect(try roundTrip(value) == value) }
        for value in ShoppingListItemState.allCases { #expect(try roundTrip(value) == value) }
        for value in ShoppingListItemOrigin.allCases { #expect(try roundTrip(value) == value) }
        for value in QuantityFamily.allCases { #expect(try roundTrip(value) == value) }
        for value in Weekday.allCases { #expect(try roundTrip(value) == value) }
    }
}
