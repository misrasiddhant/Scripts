import CompanionDomain
import Foundation
import SwiftData

extension RecipeRecord: DomainMappedRecord {
    /// The domain value this record stores.
    public typealias DomainValue = Recipe

    /// Creates a record holding every field of the recipe.
    public convenience init(from recipe: Recipe) {
        self.init()
        update(from: recipe)
    }

    /// Overwrites every stored field with the recipe; its ingredient lines are separate records.
    public func update(from recipe: Recipe) {
        identifier = recipe.id.rawValue
        title = recipe.title
        cuisineRaw = recipe.cuisine.rawValue
        baseServings = recipe.baseServings
        stepsEncoded = StoredStringList.encode(recipe.steps)
        sourceURL = recipe.sourceURL
        prepMinutes = recipe.prepMinutes
        tagsEncoded = StoredStringList.encode(recipe.tags)
    }

    /// The recipe this record holds.
    public func toDomain() -> Recipe {
        Recipe(
            id: RecipeID(rawValue: identifier),
            title: title,
            cuisine: Cuisine(rawValue: cuisineRaw) ?? StoredEnumFallback.cuisine,
            baseServings: baseServings,
            steps: StoredStringList.decode(stepsEncoded),
            sourceURL: sourceURL,
            prepMinutes: prepMinutes,
            tags: StoredStringList.decode(tagsEncoded)
        )
    }
}
