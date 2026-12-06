import SwiftUI

/// A 56 pt circular Add button with system glass, one of the few floating elements allowed to use glass.
///
/// States: default shows the plus symbol; pressed uses the system button feedback; disabled (use `.disabled`) is
/// dimmed by the system. The touch target is the full 56 pt circle, above the 44 pt minimum. Place it with
/// `floatingAddButtonPlacement()`.
public struct FloatingAddButton: View {
    private let accessibilityText: String
    private let action: @MainActor () -> Void

    /// Creates the button; the label is a sentence such as "Add a meal".
    public init(accessibilityLabel: String, action: @escaping @MainActor () -> Void) {
        self.accessibilityText = accessibilityLabel
        self.action = action
    }

    /// The plus symbol on a glass circle.
    public var body: some View {
        Button(action: action) {
            Image(systemName: "plus")
                .font(TextStyleToken.cardTitle.font)
                .fontWeight(symbolWeight(for: TextStyleToken.cardTitle.textStyle))
                .foregroundStyle(CompanionColor.accentText)
                .frame(
                    width: Sizing.floatingAddButtonDiameter,
                    height: Sizing.floatingAddButtonDiameter
                )
                .floatingGlass(in: Circle())
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .frame(minWidth: Sizing.touchTargetMinimum, minHeight: Sizing.touchTargetMinimum)
        .accessibilityLabel(accessibilityText)
    }
}

extension View {
    /// Places the view at the bottom trailing corner: 20 pt from the right edge and 16 pt above the tab bar.
    ///
    /// Use it on a `FloatingAddButton` inside an overlay of the tab content, which ends at the top of the tab bar.
    public func floatingAddButtonPlacement() -> some View {
        frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
            .padding(.trailing, Spacing.l)
            .padding(.bottom, Spacing.m)
    }
}

#Preview("Floating add button, default") {
    Color.clear
        .overlay { FloatingAddButton(accessibilityLabel: "Add a meal", action: {}).floatingAddButtonPlacement() }
}

#Preview("Floating add button, disabled") {
    Color.clear
        .overlay {
            FloatingAddButton(accessibilityLabel: "Add a meal", action: {})
                .disabled(true)
                .floatingAddButtonPlacement()
        }
}

#Preview("Floating add button, AX5") {
    Color.clear
        .overlay { FloatingAddButton(accessibilityLabel: "Add a meal", action: {}).floatingAddButtonPlacement() }
        .environment(\.dynamicTypeSize, .accessibility5)
}

#Preview("Floating add button, dark") {
    Color.clear
        .overlay { FloatingAddButton(accessibilityLabel: "Add a meal", action: {}).floatingAddButtonPlacement() }
        .preferredColorScheme(.dark)
}
