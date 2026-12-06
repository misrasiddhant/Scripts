import Testing
@testable import CompanionDesignSystem

private let contentWithButton = EmptyStateContent(
    symbolName: "fork.knife", title: "No meals planned", message: "Plan a meal.", buttonTitle: "Plan a meal"
)
private let contentWithoutButton = EmptyStateContent(
    symbolName: "fork.knife", title: "No meals planned", message: "Plan a meal."
)

@Test("An empty state with no action has no button")
func emptyStateWithNoActionHasNoButton() {
    #expect(contentWithButton.showsButton(hasAction: false) == false)
    #expect(contentWithoutButton.showsButton(hasAction: true) == false)
}

@Test("An empty state with a button title and an action has one button")
func emptyStateWithTitleAndActionHasOneButton() {
    #expect(contentWithButton.showsButton(hasAction: true))
}

@Test("The empty state symbol is 48 points")
func emptyStateSymbolIsFortyEightPoints() {
    #expect(Sizing.emptyStateSymbolSize == 48)
}

@Test("The empty state reads as one sentence for VoiceOver")
func emptyStateReadsAsOneSentence() {
    #expect(contentWithoutButton.accessibilitySentence == "No meals planned. Plan a meal.")
}
