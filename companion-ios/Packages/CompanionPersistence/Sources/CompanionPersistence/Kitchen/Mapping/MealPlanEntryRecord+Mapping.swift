import CompanionDomain
import Foundation
import SwiftData

extension MealPlanEntryRecord: DomainMappedRecord {
    /// The domain value this record stores.
    public typealias DomainValue = MealPlanEntry

    /// Creates a record holding every field of the entry; call `resolveRelationships(in:)` after inserting it.
    public convenience init(from entry: MealPlanEntry) {
        self.init()
        update(from: entry)
    }

    /// Overwrites every stored field with the entry, and drops a linked recipe or source dinner that no longer
    /// matches.
    public func update(from entry: MealPlanEntry) {
        identifier = entry.id.rawValue
        dayNumber = entry.date.daysSinceEpoch
        slotRaw = entry.slot.rawValue
        recipeIdentifier = entry.recipe.rawValue
        servings = entry.servings
        kindRaw = entry.kind.rawValue
        sourceEntryIdentifier = entry.sourceEntry?.rawValue
        statusRaw = entry.status.rawValue
        if let linked = recipe, linked.identifier != recipeIdentifier { recipe = nil }
        if let linked = sourceEntry, linked.identifier != sourceEntryIdentifier { sourceEntry = nil }
    }

    /// The entry this record holds, built from the stored identifiers (it does not need the relationships).
    public func toDomain() -> MealPlanEntry {
        MealPlanEntry(
            id: MealPlanEntryID(rawValue: identifier),
            date: CalendarDay(daysSinceEpoch: dayNumber),
            slot: MealSlot(rawValue: slotRaw) ?? StoredEnumFallback.slot,
            recipe: RecipeID(rawValue: recipeIdentifier),
            servings: servings,
            kind: MealKind(rawValue: kindRaw) ?? StoredEnumFallback.kind,
            sourceEntry: sourceEntryIdentifier.map { value in MealPlanEntryID(rawValue: value) },
            status: MealStatus(rawValue: statusRaw) ?? StoredEnumFallback.status
        )
    }

    /// Links the recipe and, for a leftover, the source dinner named by the stored identifiers; a missing one stays
    /// nil.
    public func resolveRelationships(in context: ModelContext) throws {
        if recipe?.identifier != recipeIdentifier {
            recipe = try RecipeRecord.first(withIdentifier: recipeIdentifier, in: context)
        }
        if let wanted = sourceEntryIdentifier {
            if sourceEntry?.identifier != wanted {
                sourceEntry = try MealPlanEntryRecord.first(withIdentifier: wanted, in: context)
            }
        } else if sourceEntry != nil {
            sourceEntry = nil
        }
    }
}
