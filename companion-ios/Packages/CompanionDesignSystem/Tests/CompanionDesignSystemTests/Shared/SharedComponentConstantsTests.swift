import Testing
@testable import CompanionDesignSystem

@Test("An inline field error shows nothing for nil or empty text")
func inlineFieldErrorShowsNothingForNilOrEmptyText() {
    #expect(InlineFieldError.visibleMessage(for: nil) == nil)
    #expect(InlineFieldError.visibleMessage(for: "") == nil)
}

@Test("An inline field error shows its message when there is one")
func inlineFieldErrorShowsItsMessage() {
    #expect(InlineFieldError.visibleMessage(for: "Enter a number.") == "Enter a number.")
}

@Test("Sections are 32 points apart and a header is 8 points above its content")
func sectionSpacingUsesTheTokens() {
    #expect(SectionHeader.sectionSpacing == 32)
    #expect(SectionHeader.contentSpacing == 8)
}

@Test("The floating Add button is 56 points and meets the 44 point touch target")
func floatingAddButtonMeetsTheTouchTarget() {
    #expect(Sizing.floatingAddButtonDiameter == 56)
    #expect(Sizing.floatingAddButtonDiameter >= Sizing.touchTargetMinimum)
}

@Test("Cards are padded 16 points, rounded 20 points and stacked 12 points apart")
func cardMetricsUseTheTokens() {
    #expect(Sizing.cardPadding == 16)
    #expect(Radius.card == 20)
    #expect(Spacing.s == 12)
}
