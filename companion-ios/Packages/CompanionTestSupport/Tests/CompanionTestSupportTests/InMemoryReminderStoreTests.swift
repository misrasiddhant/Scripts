import CompanionDomain
@testable import CompanionTestSupport
import Testing

@Suite("InMemoryReminderStore")
struct InMemoryReminderStoreTests {
    @Test("The in-memory store passes the shared reminder store contract")
    func passesContract() async {
        await ReminderStoreContract.run { InMemoryReminderStore() }
    }

    @Test("A denied store throws accessDenied from every call")
    func deniedAccess() async {
        let store = InMemoryReminderStore(access: .denied)
        await ReminderStoreContract.expectError(.accessDenied) { _ = try await store.lists() }
        await ReminderStoreContract.expectError(.accessDenied) { _ = try await store.findOrCreateList(title: "A") }
        await ReminderStoreContract.expectError(.accessDenied) { _ = try await store.items(inList: "x") }
        await ReminderStoreContract.expectError(.accessDenied) {
            _ = try await store.addItem(title: "A", note: nil, dueDay: nil, toList: "x")
        }
        await ReminderStoreContract.expectError(.accessDenied) {
            try await store.updateItem(identifier: "x", title: "A", note: nil)
        }
        await ReminderStoreContract.expectError(.accessDenied) {
            try await store.setCompletion(identifier: "x", isCompleted: true)
        }
        await ReminderStoreContract.expectError(.accessDenied) { try await store.deleteItem(identifier: "x") }
    }

    @Test("A restricted store throws accessRestricted")
    func restrictedAccess() async {
        let store = InMemoryReminderStore(access: .restricted)
        await ReminderStoreContract.expectError(.accessRestricted) { _ = try await store.lists() }
    }

    @Test("Access can be switched off and on again")
    func accessSwitching() async throws {
        let store = InMemoryReminderStore()
        _ = try await store.findOrCreateList(title: "Groceries")
        await store.setAccess(.denied)
        await ReminderStoreContract.expectError(.accessDenied) { _ = try await store.lists() }
        await store.setAccess(.granted)
        let lists = try await store.lists()
        #expect(lists.count == 1)
    }

    @Test("Completing a reminder stamps the clock's time")
    func completionUsesClock() async throws {
        let clock = FixedClock(now: Timestamp(secondsSince1970: 1_000))
        let store = InMemoryReminderStore(clock: clock)
        let list = try await store.findOrCreateList(title: "Groceries")
        let identifier = try await store.addItem(title: "Milk", note: nil, dueDay: nil, toList: list.identifier)
        try await store.setCompletion(identifier: identifier, isCompleted: true)
        let items = try await store.items(inList: list.identifier)
        #expect(items.first?.completedAt == Timestamp(secondsSince1970: 1_000))
    }

    @Test("Reminders in one list are not shown in another")
    func listsAreSeparate() async throws {
        let store = InMemoryReminderStore()
        let groceries = try await store.findOrCreateList(title: "Groceries")
        let chores = try await store.findOrCreateList(title: "Chores")
        _ = try await store.addItem(title: "Milk", note: nil, dueDay: nil, toList: groceries.identifier)
        let choreItems = try await store.items(inList: chores.identifier)
        #expect(choreItems.isEmpty)
    }

    @Test("Updating a reminder keeps its due day and completion")
    func updateKeepsOtherFields() async throws {
        let store = InMemoryReminderStore()
        let list = try await store.findOrCreateList(title: "Groceries")
        let due = KitchenBuilders.day(2026, 3, 2)
        let identifier = try await store.addItem(title: "Milk", note: nil, dueDay: due, toList: list.identifier)
        try await store.setCompletion(identifier: identifier, isCompleted: true)
        try await store.updateItem(identifier: identifier, title: "Oat milk", note: "x")
        let items = try await store.items(inList: list.identifier)
        #expect(items.first?.dueDay == due)
        #expect(items.first?.isCompleted == true)
    }
}
