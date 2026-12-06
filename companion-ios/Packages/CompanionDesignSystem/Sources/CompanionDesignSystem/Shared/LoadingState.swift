import SwiftUI

/// A centred progress indicator with an accessible label, for loading states.
///
/// States: loading shows the spinner and the label; show the content, an `EmptyState` or an error instead when
/// loading ends.
public struct LoadingState: View {
    private let label: String

    /// Creates a loading state; the label is a short sentence such as "Loading your meals".
    public init(label: String) {
        self.label = label
    }

    /// The spinner and its label, centred.
    public var body: some View {
        ProgressView {
            Text(label)
                .font(TextStyleToken.secondaryDetail.font)
        }
        .progressViewStyle(.circular)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(label)
    }
}

#Preview("Loading state, default") {
    LoadingState(label: "Loading your meals")
}

#Preview("Loading state, AX5") {
    LoadingState(label: "Loading your meals")
        .environment(\.dynamicTypeSize, .accessibility5)
}

#Preview("Loading state, dark") {
    LoadingState(label: "Loading your meals")
        .preferredColorScheme(.dark)
}
