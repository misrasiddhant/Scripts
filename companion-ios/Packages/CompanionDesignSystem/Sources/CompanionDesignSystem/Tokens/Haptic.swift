#if canImport(UIKit)
import UIKit
#endif

/// The only haptics the app uses: a success tap and a selection tick. No other haptics.
public enum Haptic: CaseIterable, Sendable {
    /// A success notification, for a completed action.
    case success
    /// A selection tick, for a change of selection.
    case selection

    /// Plays the haptic on iOS; does nothing on platforms without haptics.
    @MainActor
    public func play() {
        #if canImport(UIKit)
        switch self {
        case .success:
            UINotificationFeedbackGenerator().notificationOccurred(.success)
        case .selection:
            UISelectionFeedbackGenerator().selectionChanged()
        }
        #endif
    }
}
