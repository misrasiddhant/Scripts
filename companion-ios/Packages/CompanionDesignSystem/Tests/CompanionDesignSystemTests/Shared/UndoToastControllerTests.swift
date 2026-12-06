import Testing
@testable import CompanionDesignSystem

/// Records the durations a fake sleep was asked to wait.
private actor SleepRecorder {
    private(set) var durations: [Duration] = []

    func record(_ duration: Duration) {
        durations.append(duration)
    }
}

/// A fake sleep that returns at once, so the toast expires without waiting.
private func instantSleep(_ recorder: SleepRecorder) -> UndoToastSleep {
    { duration in await recorder.record(duration) }
}

/// A fake sleep that never finishes until its task is cancelled, and never calls real sleep.
private func neverEndingSleep(_ recorder: SleepRecorder) -> UndoToastSleep {
    { duration in
        await recorder.record(duration)
        while !Task.isCancelled {
            await Task.yield()
        }
        throw CancellationError()
    }
}

@MainActor
@Test("The undo toast dismisses itself after the duration using the injected sleep")
func undoToastDismissesAfterTheDuration() async {
    let recorder = SleepRecorder()
    let controller = UndoToastController(sleep: instantSleep(recorder))
    controller.show(message: "Meal deleted", onUndo: {})
    #expect(controller.toast?.message == "Meal deleted")
    await controller.waitForTimer()
    #expect(controller.toast == nil)
    #expect(await recorder.durations == [undoToastDuration])
}

@MainActor
@Test("Undo cancels the timer and runs the undo action exactly once")
func undoRunsTheActionExactlyOnce() async {
    let recorder = SleepRecorder()
    let controller = UndoToastController(sleep: neverEndingSleep(recorder))
    var undoCount = 0
    controller.show(message: "Meal deleted", onUndo: { undoCount += 1 })
    controller.undo()
    controller.undo()
    await controller.waitForTimer()
    #expect(undoCount == 1)
    #expect(controller.toast == nil)
}

@MainActor
@Test("A new toast replaces the old one and restarts the timer")
func newToastReplacesTheOldOneAndRestartsTheTimer() async {
    let recorder = SleepRecorder()
    let controller = UndoToastController(sleep: neverEndingSleep(recorder))
    var firstUndoCount = 0
    var secondUndoCount = 0
    controller.show(message: "First", onUndo: { firstUndoCount += 1 })
    let firstIdentifier = controller.toast?.id
    controller.show(message: "Second", onUndo: { secondUndoCount += 1 })
    #expect(controller.toast?.message == "Second")
    #expect(controller.toast?.id != firstIdentifier)
    controller.undo()
    #expect(firstUndoCount == 0)
    #expect(secondUndoCount == 1)
    await controller.waitForTimer()
}

@MainActor
@Test("Dismissing the toast does not run the undo action")
func dismissDoesNotRunTheUndoAction() async {
    let recorder = SleepRecorder()
    let controller = UndoToastController(sleep: neverEndingSleep(recorder))
    var undoCount = 0
    controller.show(message: "Meal deleted", onUndo: { undoCount += 1 })
    controller.dismiss()
    #expect(controller.toast == nil)
    #expect(undoCount == 0)
}

@Test("The undo toast stays visible for 5 seconds")
func undoToastDurationIsFiveSeconds() {
    #expect(undoToastDuration == .seconds(5))
}
