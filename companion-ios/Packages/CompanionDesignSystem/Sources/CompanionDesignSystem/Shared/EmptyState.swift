import SwiftUI

/// A centred empty state: a 48 pt symbol, a Headline line, a Subheadline line and at most one button.
///
/// States: default shows the content with 48 pt (`Spacing.xxxl`) above it; with no action there is no button; the
/// button is pressed or disabled by the system button style. This view is the empty state, so loading and error
/// states are `LoadingState` and `InlineFieldError`.
public struct EmptyState: View {
    @ScaledMetric(relativeTo: .largeTitle) private var symbolSize = Sizing.emptyStateSymbolSize

    private let content: EmptyStateContent
    private let action: (@MainActor () -> Void)?

    /// Creates an empty state; pass an action only when the content has a button title.
    public init(content: EmptyStateContent, action: (@MainActor () -> Void)? = nil) {
        self.content = content
        self.action = action
    }

    /// The symbol, the two lines and the optional button, stacked vertically.
    public var body: some View {
        VStack(spacing: Spacing.m) {
            VStack(spacing: Spacing.xs) {
                Image(systemName: content.symbolName)
                    .resizable()
                    .scaledToFit()
                    .frame(width: symbolSize, height: symbolSize)
                    .hierarchicalSymbol()
                    .foregroundStyle(Color.secondary)
                    .accessibilityHidden(true)
                Text(content.title)
                    .font(TextStyleToken.cardTitle.font)
                    .multilineTextAlignment(.center)
                Text(content.message)
                    .font(TextStyleToken.secondaryDetail.font)
                    .foregroundStyle(Color.secondary)
                    .multilineTextAlignment(.center)
            }
            .accessibilityElement(children: .combine)
            .accessibilityLabel(content.accessibilitySentence)
            if content.showsButton(hasAction: action != nil), let buttonTitle = content.buttonTitle, let action {
                Button(action: action) {
                    Text(buttonTitle)
                        .font(TextStyleToken.cardTitle.font)
                        .frame(minWidth: Sizing.touchTargetMinimum, minHeight: Sizing.touchTargetMinimum)
                }
                .buttonStyle(.borderedProminent)
                .tint(CompanionColor.accent)
                .foregroundStyle(CompanionColor.onAccent)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.top, Spacing.xxxl)
        .padding(.horizontal, Spacing.l)
    }
}

private let previewContent = EmptyStateContent(
    symbolName: "fork.knife",
    title: "No meals planned",
    message: "Plan a meal to see it here.",
    buttonTitle: "Plan a meal"
)

private let previewContentWithoutButton = EmptyStateContent(
    symbolName: "fork.knife",
    title: "No meals planned",
    message: "Plan a meal to see it here."
)

#Preview("Empty state, with button") {
    EmptyState(content: previewContent, action: {})
}

#Preview("Empty state, no button") {
    EmptyState(content: previewContentWithoutButton)
}

#Preview("Empty state, AX5") {
    EmptyState(content: previewContent, action: {})
        .environment(\.dynamicTypeSize, .accessibility5)
}

#Preview("Empty state, dark") {
    EmptyState(content: previewContent, action: {})
        .preferredColorScheme(.dark)
}
