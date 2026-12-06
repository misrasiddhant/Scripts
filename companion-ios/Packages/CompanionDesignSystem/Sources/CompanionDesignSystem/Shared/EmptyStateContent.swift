/// The words and symbol of an empty state, as plain data so they can be tested without rendering.
public struct EmptyStateContent: Equatable, Sendable {
    /// The SF Symbol name.
    public let symbolName: String
    /// The one Headline line.
    public let title: String
    /// The one Subheadline line.
    public let message: String
    /// The title of the one optional button, or nil for no button.
    public let buttonTitle: String?

    /// Creates the content of an empty state.
    public init(symbolName: String, title: String, message: String, buttonTitle: String? = nil) {
        self.symbolName = symbolName
        self.title = title
        self.message = message
        self.buttonTitle = buttonTitle
    }

    /// Whether a button is shown: it needs both a button title and an action.
    public func showsButton(hasAction: Bool) -> Bool {
        buttonTitle != nil && hasAction
    }

    /// The sentence VoiceOver reads for the text of the empty state.
    public var accessibilitySentence: String {
        "\(title). \(message)"
    }
}
