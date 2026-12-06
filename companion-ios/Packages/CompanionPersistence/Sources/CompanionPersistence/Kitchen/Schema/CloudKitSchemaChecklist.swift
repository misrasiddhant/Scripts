/// # CloudKit schema review checklist
///
/// The store syncs to the private CloudKit database, which accepts only part of what SwiftData can model. If a model
/// breaks a rule, creating the production container fails, or sync silently stops. A reviewer checks every model
/// change in `Kitchen/Models` (and in each later feature's schema step) against this list.
///
/// Checked by `KitchenSchemaValidationTests` at runtime (by reflecting over the SwiftData `Schema`, or by scanning
/// the model source files where SwiftData offers no runtime view):
///
/// - [x] Every model is a `final class` marked `@Model` (source scan).
/// - [x] Every stored property is optional or has a default value (source scan: every `public var` has `=`; also
///   proved at compile time, because each model's `init()` assigns nothing).
/// - [x] No unique constraints: no `.unique` attribute option and no `#Unique` macro (source scan only; the tests
///   do not read uniqueness from SwiftData's reflection API, so they cannot break if that API differs).
/// - [x] Every relationship is optional (reflection: `Schema.Relationship.isOptional`).
/// - [x] No relationship uses the `.deny` delete rule (reflection and source scan).
/// - [x] Every relationship has an inverse: each `@Relationship` declares `inverse:` (source scan), and the
///   destination entity has a relationship back (reflection).
///
/// Checked by the reviewer only:
///
/// - [ ] `@Relationship(inverse:)` is written on exactly one side of each pair; the other side is a plain optional.
/// - [ ] No ordered relationships: CloudKit does not keep the order of to-many relationships. Keep order in data
///   (recipe steps are one encoded list; a future ordered list needs an explicit position attribute).
/// - [ ] Attribute types are ones CloudKit stores: `String`, `Int`, `Double`, `Bool`, `Date`, `Data`, and their
///   optionals. Enums are stored as raw `String`s, amounts as a base-unit `Double` plus a family `String`,
///   `CalendarDay` as an `Int` (days since 1970-01-01), `Timestamp` as a `Double`, lists of strings as one JSON
///   `String` (see `StoredStringList`).
/// - [ ] No property is named after a reserved Core Data or CloudKit name (`description`, `hash`, `entity`,
///   `objectID`, `isDeleted`, `recordName`, and similar).
/// - [ ] After the CloudKit schema is deployed to production, changes are additive only: add entities and optional
///   or defaulted attributes; never rename, delete, or change the type of an attribute or relationship.
/// - [ ] Each schema step is a new `VersionedSchema` listed in `CompanionMigrationPlan` with a lightweight stage
///   (see that type for the pattern).
/// - [ ] The app target, not this package, adds the iCloud (CloudKit) and App Group entitlements and the
///   Background Modes remote-notification capability (FND7).
enum CloudKitSchemaChecklist {
    /// Text that must never appear in a model source file, because each declares something CloudKit rejects.
    static let forbiddenModelSourceFragments: [String] = ["@Attribute(.unique", "#Unique", ".deny"]
}
