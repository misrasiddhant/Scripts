import CompanionDomain

/// Whether the fake store lets calls through, so tests can simulate a denied or restricted permission.
public enum ReminderAccessState: Sendable, Equatable {
    /// Calls work.
    case granted
    /// Every call throws `ReminderStoreError.accessDenied`.
    case denied
    /// Every call throws `ReminderStoreError.accessRestricted`.
    case restricted
}

/// A Reminders store held in memory. For tests only; it passes `ReminderStoreContract`.
public actor InMemoryReminderStore: ReminderStore {
    private var access: ReminderAccessState
    private var listRecords: [ReminderListSummary] = []
    private var itemRecords: [ReminderItem] = []
    private var nextNumber: Int = 1
    private let clock: any WallClock

    /// Creates an empty store; the clock stamps `completedAt` when a reminder is completed.
    public init(access: ReminderAccessState = .granted, clock: any WallClock) {
        self.access = access
        self.clock = clock
    }

    /// Creates an empty store whose completion time is a fixed instant.
    public init(access: ReminderAccessState = .granted) {
        self.access = access
        self.clock = FixedClock(now: Timestamp(secondsSince1970: 0))
    }

    /// Changes whether calls are allowed.
    public func setAccess(_ newState: ReminderAccessState) {
        access = newState
    }

    public func lists() async throws -> [ReminderListSummary] {
        try checkAccess()
        return listRecords
    }

    public func findOrCreateList(title: String) async throws -> ReminderListSummary {
        try checkAccess()
        for existing in listRecords where existing.title == title {
            return existing
        }
        let created = ReminderListSummary(identifier: makeIdentifier(prefix: "list"), title: title)
        listRecords.append(created)
        return created
    }

    public func items(inList listIdentifier: String) async throws -> [ReminderItem] {
        try checkAccess()
        try requireList(listIdentifier)
        return itemRecords.filter { record in record.listIdentifier == listIdentifier }
    }

    public func addItem(
        title: String,
        note: String?,
        dueDay: CalendarDay?,
        toList listIdentifier: String
    ) async throws -> String {
        try checkAccess()
        try requireList(listIdentifier)
        let identifier = makeIdentifier(prefix: "item")
        itemRecords.append(
            ReminderItem(
                identifier: identifier,
                listIdentifier: listIdentifier,
                title: title,
                note: note,
                dueDay: dueDay,
                isCompleted: false,
                completedAt: nil
            )
        )
        return identifier
    }

    public func updateItem(identifier: String, title: String, note: String?) async throws {
        try checkAccess()
        let position = try requireItemPosition(identifier)
        let old = itemRecords[position]
        itemRecords[position] = ReminderItem(
            identifier: old.identifier,
            listIdentifier: old.listIdentifier,
            title: title,
            note: note,
            dueDay: old.dueDay,
            isCompleted: old.isCompleted,
            completedAt: old.completedAt
        )
    }

    public func setCompletion(identifier: String, isCompleted: Bool) async throws {
        try checkAccess()
        let position = try requireItemPosition(identifier)
        let old = itemRecords[position]
        itemRecords[position] = ReminderItem(
            identifier: old.identifier,
            listIdentifier: old.listIdentifier,
            title: old.title,
            note: old.note,
            dueDay: old.dueDay,
            isCompleted: isCompleted,
            completedAt: isCompleted ? clock.now : nil
        )
    }

    public func deleteItem(identifier: String) async throws {
        try checkAccess()
        let position = try requireItemPosition(identifier)
        itemRecords.remove(at: position)
    }

    private func checkAccess() throws {
        switch access {
        case .granted: return
        case .denied: throw ReminderStoreError.accessDenied
        case .restricted: throw ReminderStoreError.accessRestricted
        }
    }

    private func requireList(_ listIdentifier: String) throws {
        let found = listRecords.contains { record in record.identifier == listIdentifier }
        if !found { throw ReminderStoreError.listNotFound }
    }

    private func requireItemPosition(_ identifier: String) throws -> Int {
        guard let position = itemRecords.firstIndex(where: { record in record.identifier == identifier }) else {
            throw ReminderStoreError.itemNotFound
        }
        return position
    }

    private func makeIdentifier(prefix: String) -> String {
        let identifier = "\(prefix)-\(nextNumber)"
        nextNumber += 1
        return identifier
    }
}
