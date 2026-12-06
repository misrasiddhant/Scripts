/// Why a reminder store call failed. A refused permission is an error value, never a crash.
public enum ReminderStoreError: Error, Sendable, Equatable {
    /// The person denied access to Reminders.
    case accessDenied

    /// Access to Reminders is restricted, for example by parental controls or device management.
    case accessRestricted

    /// No reminder list has the given identifier.
    case listNotFound

    /// No reminder has the given identifier.
    case itemNotFound

    /// The underlying store failed for another reason.
    case storeFailure(message: String)
}
