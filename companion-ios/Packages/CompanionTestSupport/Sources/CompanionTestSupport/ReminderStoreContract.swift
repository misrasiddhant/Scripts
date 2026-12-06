import CompanionDomain
import Testing

/// The shared behavioural expectations every `ReminderStore` must meet.
///
/// The in-memory fake runs them in CompanionTestSupport's tests, and the future EventKit adapter (FND8) must pass the
/// same contract, so the fake and the real store cannot drift apart. Call `run` from a Swift Testing test with a
/// factory that makes a fresh, empty, permitted store each time it is called.
public enum ReminderStoreContract {
    /// Runs every expectation, each against a fresh store from the factory.
    public static func run(makeStore: () async -> any ReminderStore) async {
        await findOrCreateListIsIdempotent(await makeStore())
        await addedItemCanBeReadBack(await makeStore())
        await updateChangesTitleAndNote(await makeStore())
        await completionSetsAndClearsCompletedAt(await makeStore())
        await deleteRemovesItem(await makeStore())
        await missingListAndItemGiveTypedErrors(await makeStore())
    }

    /// Expects the operation to throw exactly this error.
    public static func expectError(
        _ expected: ReminderStoreError,
        _ operation: () async throws -> Void
    ) async {
        do {
            try await operation()
            Issue.record("Expected \(expected) but the call succeeded")
        } catch let error as ReminderStoreError {
            #expect(error == expected)
        } catch {
            Issue.record("Expected \(expected) but got a different error: \(error)")
        }
    }

    private static func findOrCreateListIsIdempotent(_ store: any ReminderStore) async {
        do {
            let first = try await store.findOrCreateList(title: "Groceries")
            let second = try await store.findOrCreateList(title: "Groceries")
            #expect(first == second)
            #expect(first.title == "Groceries")
            let other = try await store.findOrCreateList(title: "Chores")
            #expect(other.identifier != first.identifier)
            let all = try await store.lists()
            #expect(all.filter { list in list.title == "Groceries" }.count == 1)
            #expect(all.contains(other))
        } catch {
            Issue.record("findOrCreateList contract failed: \(error)")
        }
    }

    private static func addedItemCanBeReadBack(_ store: any ReminderStore) async {
        do {
            let list = try await store.findOrCreateList(title: "Groceries")
            let due = CalendarDay(year: 2026, month: 3, day: 2)
            let identifier = try await store.addItem(
                title: "Milk", note: "2 litres", dueDay: due, toList: list.identifier)
            let items = try await store.items(inList: list.identifier)
            #expect(items.count == 1)
            guard let item = items.first else { return }
            #expect(item.identifier == identifier)
            #expect(item.listIdentifier == list.identifier)
            #expect(item.title == "Milk")
            #expect(item.note == "2 litres")
            #expect(item.dueDay == due)
            #expect(item.isCompleted == false)
            #expect(item.completedAt == nil)
        } catch {
            Issue.record("add and read contract failed: \(error)")
        }
    }

    private static func updateChangesTitleAndNote(_ store: any ReminderStore) async {
        do {
            let list = try await store.findOrCreateList(title: "Groceries")
            let identifier = try await store.addItem(title: "Milk", note: nil, dueDay: nil, toList: list.identifier)
            try await store.updateItem(identifier: identifier, title: "Oat milk", note: "Unsweetened")
            let items = try await store.items(inList: list.identifier)
            #expect(items.count == 1)
            #expect(items.first?.title == "Oat milk")
            #expect(items.first?.note == "Unsweetened")
        } catch {
            Issue.record("update contract failed: \(error)")
        }
    }

    private static func completionSetsAndClearsCompletedAt(_ store: any ReminderStore) async {
        do {
            let list = try await store.findOrCreateList(title: "Groceries")
            let identifier = try await store.addItem(title: "Eggs", note: nil, dueDay: nil, toList: list.identifier)
            try await store.setCompletion(identifier: identifier, isCompleted: true)
            let completed = try await store.items(inList: list.identifier)
            #expect(completed.first?.isCompleted == true)
            #expect(completed.first?.completedAt != nil)
            try await store.setCompletion(identifier: identifier, isCompleted: false)
            let reopened = try await store.items(inList: list.identifier)
            #expect(reopened.first?.isCompleted == false)
            #expect(reopened.first?.completedAt == nil)
        } catch {
            Issue.record("completion contract failed: \(error)")
        }
    }

    private static func deleteRemovesItem(_ store: any ReminderStore) async {
        do {
            let list = try await store.findOrCreateList(title: "Groceries")
            let keep = try await store.addItem(title: "Rice", note: nil, dueDay: nil, toList: list.identifier)
            let remove = try await store.addItem(title: "Salt", note: nil, dueDay: nil, toList: list.identifier)
            try await store.deleteItem(identifier: remove)
            let items = try await store.items(inList: list.identifier)
            #expect(items.map { item in item.identifier } == [keep])
        } catch {
            Issue.record("delete contract failed: \(error)")
        }
    }

    private static func missingListAndItemGiveTypedErrors(_ store: any ReminderStore) async {
        await expectError(.listNotFound) {
            _ = try await store.items(inList: "no-such-list")
        }
        await expectError(.listNotFound) {
            _ = try await store.addItem(title: "Milk", note: nil, dueDay: nil, toList: "no-such-list")
        }
        await expectError(.itemNotFound) {
            try await store.updateItem(identifier: "no-such-item", title: "x", note: nil)
        }
        await expectError(.itemNotFound) {
            try await store.setCompletion(identifier: "no-such-item", isCompleted: true)
        }
        await expectError(.itemNotFound) {
            try await store.deleteItem(identifier: "no-such-item")
        }
    }
}
