import SwiftData

/// A SwiftData record that maps losslessly to and from one domain value.
///
/// The domain types know nothing about persistence; all mapping lives in this package. Recommended write pattern:
///
/// ```swift
/// let record = IngredientRecord(from: ingredient)
/// context.insert(record)
/// try record.resolveRelationships(in: context)   // only records that point at other records have this
/// try context.save()
/// ```
///
/// Create the `ModelContainer` (see `PersistenceContainer`) before creating any record: SwiftData needs a loaded
/// container that knows the model type when a model object is created.
public protocol DomainMappedRecord: PersistentModel {
    /// The domain value this record stores.
    associatedtype DomainValue

    /// Creates a record holding every field of the domain value; relationships are left for later resolution.
    init(from value: DomainValue)

    /// Overwrites every stored field with the domain value.
    func update(from value: DomainValue)

    /// The domain value this record holds.
    func toDomain() -> DomainValue
}
