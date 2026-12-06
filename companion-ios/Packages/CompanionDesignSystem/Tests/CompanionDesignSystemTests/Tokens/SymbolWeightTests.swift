@testable import CompanionDesignSystem
import SwiftUI
import Testing

@Test("Symbols beside Large Title text use bold weight")
func symbolBesideLargeTitleIsBold() {
    #expect(symbolWeight(for: .largeTitle) == .bold)
}

@Test("Symbols beside Headline text use semibold weight")
func symbolBesideHeadlineIsSemibold() {
    #expect(symbolWeight(for: .headline) == .semibold)
}

@Test("Symbols beside body text use regular weight")
func symbolBesideBodyIsRegular() {
    #expect(symbolWeight(for: .body) == .regular)
    #expect(symbolWeight(for: .footnote) == .regular)
}
