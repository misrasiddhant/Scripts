import CompanionDomain
import Foundation

/// Stores a list of strings (aliases, tags, recipe steps) as one string attribute holding a JSON array.
///
/// Why a JSON string: CloudKit has no list-of-strings field that SwiftData maps to directly. A joined string with a
/// separator would break on text that contains the separator (recipe steps can contain anything), while JSON escapes
/// every character, keeps the order and round-trips any text losslessly. A plain `String` attribute is the simplest
/// type CloudKit accepts. The empty list is stored as `"[]"`, the default of every list attribute.
enum StoredStringList {
    /// The stored form of an empty list.
    static let emptyEncoded = "[]"

    /// The JSON text for a list; the empty list when encoding fails, which cannot happen for strings.
    static func encode(_ values: [String]) -> String {
        guard let data = try? JSONEncoder().encode(values) else { return emptyEncoded }
        return String(decoding: data, as: UTF8.self)
    }

    /// The list in a stored JSON text; an empty list when the text is not a JSON array of strings.
    static func decode(_ text: String) -> [String] {
        guard let values = try? JSONDecoder().decode([String].self, from: Data(text.utf8)) else { return [] }
        return values
    }
}

/// Stores an `AnyQuantity` as a base-unit amount plus the raw value of its `QuantityFamily`.
enum StoredQuantity {
    /// The family used when the stored text is not a known family, which only a newer app version could write.
    static let fallbackFamily = QuantityFamily.count

    /// The amount for a stored base amount and family text.
    static func quantity(baseAmount: Double, familyRaw: String) -> AnyQuantity {
        switch QuantityFamily(rawValue: familyRaw) ?? fallbackFamily {
        case .mass: return .mass(MassQuantity(baseAmount: baseAmount))
        case .volume: return .volume(VolumeQuantity(baseAmount: baseAmount))
        case .count: return .count(CountQuantity(baseAmount: baseAmount))
        }
    }
}

/// Fallback cases for stored enum text that is not a known raw value.
///
/// Records only ever hold raw values written by this mapping, so a fallback is used only when a newer app version
/// synced a case this version does not know. The defaults of the record properties use the same cases.
enum StoredEnumFallback {
    /// Used for an unknown ingredient category.
    static let category = IngredientCategory.other
    /// Used for an unknown storage place.
    static let storage = CompanionDomain.Storage.cupboard
    /// Used for an unknown cuisine.
    static let cuisine = Cuisine.indian
    /// Used for an unknown meal slot.
    static let slot = MealSlot.dinner
    /// Used for an unknown meal kind.
    static let kind = MealKind.cooked
    /// Used for an unknown meal status.
    static let status = MealStatus.planned
    /// Used for an unknown adjustment reason.
    static let reason = AdjustmentReason.manual
    /// Used for an unknown shopping list item state.
    static let shoppingState = ShoppingListItemState.open
    /// Used for an unknown shopping list item origin.
    static let shoppingOrigin = ShoppingListItemOrigin.manual
}
