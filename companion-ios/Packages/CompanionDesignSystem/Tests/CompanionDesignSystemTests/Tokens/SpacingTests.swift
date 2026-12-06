import CoreGraphics
@testable import CompanionDesignSystem
import Testing

@Test("Every spacing value is a multiple of 4")
func everySpacingValueIsMultipleOfFour() {
    for value in Spacing.scale {
        #expect(value.truncatingRemainder(dividingBy: 4) == 0, "\(value) is not on the 4-point grid")
    }
}

@Test("The spacing scale increases strictly from xxs to xxxl")
func spacingScaleIncreasesStrictly() {
    let scale = Spacing.scale
    #expect(scale.first == Spacing.xxs)
    #expect(scale.last == Spacing.xxxl)
    for index in scale.indices.dropFirst() {
        #expect(scale[index - 1] < scale[index])
    }
}

@Test("The screen edge margin is the space.l value of 20 points")
func screenEdgeMarginIsSpaceL() {
    #expect(Spacing.screenEdgeMargin == 20)
    #expect(Spacing.screenEdgeMargin == Spacing.l)
}

@Test("Sizing values for touch targets and list rows are at least 44 points")
func touchAndRowSizesAreAtLeastFortyFour() {
    #expect(Sizing.touchTargetMinimum >= 44)
    #expect(Sizing.listRowMinimumHeight >= 44)
    #expect(Sizing.floatingAddButtonDiameter == 56)
    #expect(Sizing.readableTextWidthMaximum == 672)
    #expect(Sizing.emptyStateSymbolSize == 48)
}
