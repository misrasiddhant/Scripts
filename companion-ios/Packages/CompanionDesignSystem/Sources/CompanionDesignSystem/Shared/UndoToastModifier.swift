import SwiftUI

/// Shows the controller's toast at the bottom of the content, above it, with the adaptive transition.
public struct UndoToastModifier: ViewModifier {
    private let controller: UndoToastController

    /// Creates the modifier for a controller.
    public init(controller: UndoToastController) {
        self.controller = controller
    }

    /// Overlays the current toast, if any.
    public func body(content: Content) -> some View {
        content.overlay(alignment: .bottom) {
            if let toast = controller.toast {
                UndoToast(message: toast.message) { controller.undo() }
                    .padding(Spacing.l)
                    .adaptiveTransition()
            }
        }
    }
}

extension View {
    /// Shows the undo toast of the controller at the bottom of this view.
    public func undoToast(controller: UndoToastController) -> some View {
        modifier(UndoToastModifier(controller: controller))
    }
}
