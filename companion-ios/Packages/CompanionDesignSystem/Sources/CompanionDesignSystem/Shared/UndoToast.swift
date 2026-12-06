import SwiftUI

/// A small transient bar with a message and an Undo button. It is not glass.
///
/// States: default shows the message and Undo; pressed and disabled follow the system button style. The controller
/// dismisses it after `undoToastDuration`. The caller plays the success haptic, not this view. At accessibility
/// sizes the message and the button stack vertically.
public struct UndoToast: View {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private let message: String
    private let onUndo: @MainActor () -> Void

    /// Creates the toast; the message is a sentence such as "Meal deleted".
    public init(message: String, onUndo: @escaping @MainActor () -> Void) {
        self.message = message
        self.onUndo = onUndo
    }

    /// The message and the Undo button on a solid bar.
    public var body: some View {
        layout
            .padding(Sizing.cardPadding)
            .background(
                RoundedRectangle(cornerRadius: Radius.card, style: .continuous)
                    .fill(CompanionColor.cardBackground)
            )
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(message)
            .accessibilityAction(named: "Undo") { onUndo() }
    }

    @ViewBuilder
    private var layout: some View {
        if dynamicTypeSize.isAccessibilitySize {
            VStack(alignment: .leading, spacing: Spacing.xs) {
                messageText
                undoButton
            }
        } else {
            HStack(spacing: Spacing.m) {
                messageText
                Spacer(minLength: Spacing.m)
                undoButton
            }
        }
    }

    private var messageText: some View {
        Text(message)
            .font(TextStyleToken.bodyText.font)
    }

    private var undoButton: some View {
        Button("Undo") { onUndo() }
            .font(TextStyleToken.cardTitle.font)
            .foregroundStyle(CompanionColor.accentText)
            .frame(minWidth: Sizing.touchTargetMinimum, minHeight: Sizing.touchTargetMinimum)
    }
}

#Preview("Undo toast, default") {
    UndoToast(message: "Meal deleted", onUndo: {})
        .padding(Spacing.l)
}

#Preview("Undo toast, AX5") {
    UndoToast(message: "Meal deleted", onUndo: {})
        .padding(Spacing.l)
        .environment(\.dynamicTypeSize, .accessibility5)
}

#Preview("Undo toast, dark") {
    UndoToast(message: "Meal deleted", onUndo: {})
        .padding(Spacing.l)
        .preferredColorScheme(.dark)
}
