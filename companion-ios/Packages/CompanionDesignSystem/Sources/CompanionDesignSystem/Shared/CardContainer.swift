import SwiftUI

/// A card on the secondary grouped background: 16 pt padding, 20 pt corners, no shadow and no glass.
///
/// States: default shows the content; pressed, disabled, empty, loading and error belong to the content, because the
/// card itself is a plain surface. Stack cards in a `CardStack`.
public struct CardContainer<Content: View>: View {
    private let content: Content

    /// Creates a card around the content.
    public init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    /// The padded content on a rounded solid surface.
    public var body: some View {
        content
            .padding(Sizing.cardPadding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: Radius.card, style: .continuous)
                    .fill(CompanionColor.cardBackground)
            )
    }
}

#Preview("Card, default") {
    CardContainer {
        Text("Chicken and rice, 640 kcal")
    }
    .padding(Spacing.l)
}

#Preview("Card, AX5") {
    CardContainer {
        Text("Chicken and rice, 640 kcal")
    }
    .padding(Spacing.l)
    .environment(\.dynamicTypeSize, .accessibility5)
}

#Preview("Card, dark") {
    CardContainer {
        Text("Chicken and rice, 640 kcal")
    }
    .padding(Spacing.l)
    .preferredColorScheme(.dark)
}
