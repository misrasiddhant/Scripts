import Foundation
import Observation

/// How long an undo toast stays visible before it dismisses itself.
public let undoToastDuration: Duration = .seconds(5)

/// A function that waits for a duration; tests inject a fake so they never wait for real time.
public typealias UndoToastSleep = @Sendable (Duration) async throws -> Void

/// The toast that is on screen: an identifier and its message.
public struct UndoToastItem: Equatable, Identifiable, Sendable {
    /// Identifies this showing of a toast, so a replaced toast never dismisses its replacement.
    public let id: Int
    /// The message of the toast.
    public let message: String
}

/// Runs the 5 second timer of the undo toast and holds the pending undo action.
@MainActor
@Observable
public final class UndoToastController {
    /// The toast on screen, or nil when none is shown.
    public private(set) var toast: UndoToastItem?

    @ObservationIgnored private let sleep: UndoToastSleep
    @ObservationIgnored private var pendingUndo: (@MainActor () -> Void)?
    @ObservationIgnored private var timerTask: Task<Void, Never>?
    @ObservationIgnored private var lastIdentifier = 0

    /// Creates a controller; the default sleep waits in real time.
    public init(sleep: @escaping UndoToastSleep = { duration in try await Task.sleep(for: duration) }) {
        self.sleep = sleep
    }

    /// Shows a toast, replacing any toast on screen, and restarts the timer.
    public func show(message: String, onUndo: @escaping @MainActor () -> Void) {
        timerTask?.cancel()
        lastIdentifier += 1
        let identifier = lastIdentifier
        toast = UndoToastItem(id: identifier, message: message)
        pendingUndo = onUndo
        let sleep = self.sleep
        timerTask = Task { [weak self] in
            do {
                try await sleep(undoToastDuration)
            } catch {
                return
            }
            self?.expire(identifier: identifier)
        }
    }

    /// Cancels the timer, dismisses the toast and runs the undo action once.
    public func undo() {
        guard let action = pendingUndo else { return }
        clear()
        action()
    }

    /// Dismisses the toast without running the undo action.
    public func dismiss() {
        clear()
    }

    /// Waits until the current timer has finished or was cancelled; for tests.
    public func waitForTimer() async {
        await timerTask?.value
    }

    private func expire(identifier: Int) {
        guard toast?.id == identifier else { return }
        clear()
    }

    private func clear() {
        timerTask?.cancel()
        timerTask = nil
        pendingUndo = nil
        toast = nil
    }
}
