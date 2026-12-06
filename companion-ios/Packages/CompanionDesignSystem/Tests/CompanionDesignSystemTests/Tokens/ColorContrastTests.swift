@testable import CompanionDesignSystem
import Testing

/// Background colours the text is drawn on. Dark values are the system secondary grouped and base colours.
private enum AssumedBackground {
    static let white = ColorSpec(hexValue: 0xFFFFFF)
    static let secondaryGroupedLight = ColorSpec(hexValue: 0xF2F2F7)
    static let black = ColorSpec(hexValue: 0x000000)
    static let secondaryGroupedDark = ColorSpec(hexValue: 0x1C1C1E)
}

/// The WCAG 2 minimum contrast for text.
private let minimumTextContrast = 4.5

@Test("Accent text reaches 4.5 to 1 on white and secondary grouped backgrounds in light appearance")
func accentTextMeetsContrastInLight() {
    let text = CompanionColor.accentTextSpecs.light
    #expect(text.contrastRatio(against: AssumedBackground.white) >= minimumTextContrast)
    #expect(text.contrastRatio(against: AssumedBackground.secondaryGroupedLight) >= minimumTextContrast)
}

@Test("Accent text reaches 4.5 to 1 on black and secondary grouped backgrounds in dark appearance")
func accentTextMeetsContrastInDark() {
    let text = CompanionColor.accentTextSpecs.dark
    #expect(text.contrastRatio(against: AssumedBackground.black) >= minimumTextContrast)
    #expect(text.contrastRatio(against: AssumedBackground.secondaryGroupedDark) >= minimumTextContrast)
}

@Test("Accent text reaches 4.5 to 1 on the backgrounds with Increase Contrast on")
func accentTextMeetsContrastWithIncreasedContrast() {
    let light = CompanionColor.accentTextSpecs.increasedContrastLight
    #expect(light.contrastRatio(against: AssumedBackground.white) >= minimumTextContrast)
    #expect(light.contrastRatio(against: AssumedBackground.secondaryGroupedLight) >= minimumTextContrast)

    let dark = CompanionColor.accentTextSpecs.increasedContrastDark
    #expect(dark.contrastRatio(against: AssumedBackground.black) >= minimumTextContrast)
    #expect(dark.contrastRatio(against: AssumedBackground.secondaryGroupedDark) >= minimumTextContrast)
}

@Test("The label on a Saffron fill reaches 4.5 to 1 in light, dark and Increase Contrast")
func onAccentLabelMeetsContrastOnFill() {
    let fill = CompanionColor.accentFillSpecs
    let label = CompanionColor.onAccentSpecs
    #expect(label.light.contrastRatio(against: fill.light) >= minimumTextContrast)
    #expect(label.dark.contrastRatio(against: fill.dark) >= minimumTextContrast)
    #expect(label.increasedContrastLight.contrastRatio(against: fill.increasedContrastLight) >= minimumTextContrast)
    #expect(label.increasedContrastDark.contrastRatio(against: fill.increasedContrastDark) >= minimumTextContrast)
}

@Test("The Saffron fill on white stays below 4.5 to 1, so the fill never carries text")
func saffronFillOnWhiteIsNotTextContrast() {
    let fill = CompanionColor.accentFillSpecs.light
    #expect(fill.contrastRatio(against: AssumedBackground.white) < minimumTextContrast)
}

@Test("A colour has a contrast ratio of 21 to 1 against black and white")
func contrastRatioOfBlackAndWhiteIsTwentyOne() {
    let ratio = AssumedBackground.white.contrastRatio(against: AssumedBackground.black)
    #expect(abs(ratio - 21) < 0.01)
}

@Test("Appearance selection returns the spec for light, dark and Increase Contrast")
func variantsSelectSpecForAppearance() {
    let variants = CompanionColor.accentTextSpecs
    #expect(variants.spec(darkAppearance: false, increasedContrast: false) == variants.light)
    #expect(variants.spec(darkAppearance: true, increasedContrast: false) == variants.dark)
    #expect(variants.spec(darkAppearance: false, increasedContrast: true) == variants.increasedContrastLight)
    #expect(variants.spec(darkAppearance: true, increasedContrast: true) == variants.increasedContrastDark)
}
