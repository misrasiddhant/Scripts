import SwiftUI

/// One Footnote line in the system red under a field. Never an alert.
///
/// States: error shows the message; default (nil or empty message) shows nothing and takes no space.
public struct InlineFieldError: View {
    private let message: String?

    /// Creates the error line; pass nil when the field is valid.
    public init(message: String?) {
        self.message = message
    }

    /// The message to show, or nil when there is nothing to show (nil or empty text).
    public static func visibleMessage(for message: String?) -> String? {
        guard let message, !message.isEmpty else { return nil }
        return message
    }

    /// The red line, or nothing.
    @ViewBuilder
    public var body: some View {
        if let visible = InlineFieldError.visibleMessage(for: message) {
            Text(visible)
                .font(TextStyleToken.sectionHeader.font)
                .foregroundStyle(Color.red)
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityElement(children: .combine)
                .accessibilityLabel("Error: \(visible)")
        }
    }
}

#Preview("Inline field error, error") {
    VStack {
        TextField("Servings", text: .constant(""))
        InlineFieldError(message: "Enter a number of servings.")
    }
    .padding(Spacing.l)
}

#Preview("Inline field error, no message") {
    VStack {
        TextField("Servings", text: .constant("2"))
        InlineFieldError(message: nil)
    }
    .padding(Spacing.l)
}

#Preview("Inline field error, AX5") {
    InlineFieldError(message: "Enter a number of servings.")
        .padding(Spacing.l)
        .environment(\.dynamicTypeSize, .accessibility5)
}

#Preview("Inline field error, dark") {
    InlineFieldError(message: "Enter a number of servings.")
        .padding(Spacing.l)
        .preferredColorScheme(.dark)
}
