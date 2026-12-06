@testable import CompanionDomain
import Testing

// Type separation is a compile-time property, so it cannot be a runtime test. These lines are rejected:
//     let ingredientID: IngredientID = RecipeID(rawValue: "x")
//     let sameKind = RecipeID(rawValue: "x") == IngredientID(rawValue: "x")
// because `EntityID<Recipe>` and `EntityID<Ingredient>` are different types. See the doc comment on `EntityID`.
//
// Codable round trips are not tested: JSONEncoder and JSONDecoder need Foundation, which the domain tests avoid,
// and a hand-rolled Encoder and Decoder was judged too heavy for this module. Every entity uses synthesised
// Codable over Codable parts, so the persistence layer (FND4) should cover round trips there.

@Suite("EntityID")
struct EntityIDTests {
    @Test("Two identifiers with the same text are equal")
    func equalText() {
        #expect(RecipeID(rawValue: "r1") == RecipeID(rawValue: "r1"))
    }

    @Test("Two identifiers with different text are not equal")
    func differentText() {
        #expect(RecipeID(rawValue: "r1") != RecipeID(rawValue: "r2"))
    }

    @Test("Equal identifiers collapse to one entry in a set")
    func hashing() {
        let identifiers: Set<IngredientID> = [IngredientID(rawValue: "i1"), IngredientID(rawValue: "i1")]
        #expect(identifiers.count == 1)
    }

    @Test("An identifier keeps its text")
    func keepsText() {
        #expect(PersonID(rawValue: "p1").rawValue == "p1")
    }
}
