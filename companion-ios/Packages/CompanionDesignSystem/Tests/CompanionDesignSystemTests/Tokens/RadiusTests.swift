import CoreGraphics
@testable import CompanionDesignSystem
import Testing

@Test("A concentric radius equals the outer radius minus the padding")
func concentricRadiusSubtractsPadding() {
    #expect(Radius.concentricRadius(outer: 20, padding: 16) == 4)
    #expect(Radius.concentricRadius(outer: 20, padding: 4) == 16)
}

@Test("A concentric radius with no padding equals the outer radius")
func concentricRadiusWithoutPaddingKeepsOuterRadius() {
    #expect(Radius.concentricRadius(outer: Radius.card, padding: 0) == Radius.card)
}

@Test("A concentric radius never goes below zero")
func concentricRadiusClampsAtZero() {
    #expect(Radius.concentricRadius(outer: 20, padding: 24) == 0)
}
