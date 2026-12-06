import Foundation
import SwiftData

// Lookups by domain identifier, used to resolve relationships from stored identifiers.
//
// Each type has its own function because `#Predicate` needs a concrete key path; a generic predicate over a
// protocol property is not supported by SwiftData. CloudKit cannot enforce unique identifiers, so after a sync
// conflict two records can share one; these lookups then return one of them.

extension IngredientRecord {
    /// The first ingredient record with the given domain identifier, or nil.
    public static func first(withIdentifier identifier: String, in context: ModelContext) throws -> IngredientRecord? {
        let wanted = identifier
        var descriptor = FetchDescriptor<IngredientRecord>(
            predicate: #Predicate<IngredientRecord> { record in record.identifier == wanted }
        )
        descriptor.fetchLimit = 1
        return try context.fetch(descriptor).first
    }
}

extension RecipeRecord {
    /// The first recipe record with the given domain identifier, or nil.
    public static func first(withIdentifier identifier: String, in context: ModelContext) throws -> RecipeRecord? {
        let wanted = identifier
        var descriptor = FetchDescriptor<RecipeRecord>(
            predicate: #Predicate<RecipeRecord> { record in record.identifier == wanted }
        )
        descriptor.fetchLimit = 1
        return try context.fetch(descriptor).first
    }
}

extension MealPlanEntryRecord {
    /// The first meal plan entry record with the given domain identifier, or nil.
    public static func first(withIdentifier identifier: String, in context: ModelContext) throws
        -> MealPlanEntryRecord?
    {
        let wanted = identifier
        var descriptor = FetchDescriptor<MealPlanEntryRecord>(
            predicate: #Predicate<MealPlanEntryRecord> { record in record.identifier == wanted }
        )
        descriptor.fetchLimit = 1
        return try context.fetch(descriptor).first
    }
}

extension PersonRecord {
    /// The first person record with the given domain identifier, or nil.
    public static func first(withIdentifier identifier: String, in context: ModelContext) throws -> PersonRecord? {
        let wanted = identifier
        var descriptor = FetchDescriptor<PersonRecord>(
            predicate: #Predicate<PersonRecord> { record in record.identifier == wanted }
        )
        descriptor.fetchLimit = 1
        return try context.fetch(descriptor).first
    }
}
