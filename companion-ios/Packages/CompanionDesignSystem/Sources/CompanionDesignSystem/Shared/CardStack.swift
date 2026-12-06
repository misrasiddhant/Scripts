import SwiftUI

/// A vertical stack of cards with 12 pt (`Spacing.s`) between them.
///
/// States: default shows the cards; an empty stack shows nothing, so show an `EmptyState` instead.
public struct CardStack<Content: View>: View {
    private let content: Content

    /// Creates a stack of cards.
    public init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    /// The cards, separated by `Spacing.s`.
    public var body: some View {
        VStack(spacing: Spacing.s) {
            content
        }
    }
}

#Preview("Card stack, default") {
    CardStack {
        CardContainer { Text("Breakfast") }
        CardContainer { Text("Lunch") }
    }
    .padding(Spacing.l)
}

#Preview("Card stack, AX5") {
    CardStack {
        CardContainer { Text("Breakfast") }
        CardContainer { Text("Lunch") }
    }
    .padding(Spacing.l)
    .environment(\.dynamicTypeSize, .accessibility5)
}

#Preview("Card stack, dark") {
    CardStack {
        CardContainer { Text("Breakfast") }
        CardContainer { Text("Lunch") }
    }
    .padding(Spacing.l)
    .preferredColorScheme(.dark)
}
