/// A reminder list as shown to the app.
public struct ReminderListSummary: Sendable, Hashable, Codable {
    /// The store's identifier for the list.
    public let identifier: String

    /// The list title, for example "Groceries".
    public let title: String

    /// Creates a list summary.
    public init(identifier: String, title: String) {
        self.identifier = identifier
        self.title = title
    }
}

/// One reminder in a list.
public struct ReminderItem: Sendable, Hashable, Codable {
    /// The store's identifier for the reminder.
    public let identifier: String

    /// The identifier of the list the reminder belongs to.
    public let listIdentifier: String

    /// The reminder title.
    public let title: String

    /// An optional note.
    public let note: String?

    /// The day the reminder is due, when set.
    public let dueDay: CalendarDay?

    /// Whether the reminder is ticked off.
    public let isCompleted: Bool

    /// When the reminder was completed; nil while it is not completed.
    public let completedAt: Timestamp?

    /// Creates a reminder item.
    public init(
        identifier: String,
        listIdentifier: String,
        title: String,
        note: String?,
        dueDay: CalendarDay?,
        isCompleted: Bool,
        completedAt: Timestamp?
    ) {
        self.identifier = identifier
        self.listIdentifier = listIdentifier
        self.title = title
        self.note = note
        self.dueDay = dueDay
        self.isCompleted = isCompleted
        self.completedAt = completedAt
    }
}

/// The port to Apple Reminders. Every call throws `ReminderStoreError`; when permission is denied or restricted every
/// call throws `accessDenied` or `accessRestricted`.
///
/// The in-memory fake in CompanionTestSupport and the EventKit adapter (FND8) must both pass `ReminderStoreContract`.
public protocol ReminderStore: Sendable {
    /// Lists every reminder list.
    func lists() async throws -> [ReminderListSummary]

    /// Returns the list with this title, creating it when it does not exist; calling it twice gives the same list.
    func findOrCreateList(title: String) async throws -> ReminderListSummary

    /// Reads the reminders of a list, throwing `listNotFound` for an unknown list.
    func items(inList listIdentifier: String) async throws -> [ReminderItem]

    /// Adds a reminder to a list and returns its identifier, throwing `listNotFound` for an unknown list.
    func addItem(title: String, note: String?, dueDay: CalendarDay?, toList listIdentifier: String) async throws
        -> String

    /// Replaces a reminder's title and note, throwing `itemNotFound` for an unknown reminder.
    func updateItem(identifier: String, title: String, note: String?) async throws

    /// Ticks a reminder off or on again. Completing sets `completedAt`; un-completing clears it.
    func setCompletion(identifier: String, isCompleted: Bool) async throws

    /// Deletes a reminder, throwing `itemNotFound` for an unknown reminder.
    func deleteItem(identifier: String) async throws
}
