import CompanionDesignSystem
import SwiftUI
import Testing

/// Touches one public member of every token type from outside the module, so a missing `public` fails to compile.
@MainActor
@Test("Every token type is reachable from outside the module")
func tokenSurfaceIsPublic() {
    #expect(Spacing.xs == 8)
    #expect(Radius.card == 20)
    #expect(Radius.concentricRadius(outer: 20, padding: 16) == 4)
    #expect(Sizing.cardPadding == 16)
    #expect(TextStyleToken.bodyText.textStyle == .body)
    #expect(symbolWeight(for: .headline) == .semibold)
    #expect(ColorSpec(hexValue: 0xFFFFFF).red == 1)
    #expect(ColorSpec(red: 0, green: 0, blue: 0).relativeLuminance == 0)
    #expect(CompanionColor.accentTextSpecs.light.red >= 0)
    #expect(ColorVariants(
        light: ColorSpec(hexValue: 0),
        dark: ColorSpec(hexValue: 0),
        increasedContrastLight: ColorSpec(hexValue: 0),
        increasedContrastDark: ColorSpec(hexValue: 0)
    ).light.red == 0)
    _ = CompanionColor.accent
    _ = MacroColor.protein.color
    #expect(StockStatus.have.word == "Have")
    #expect(Haptic.success != Haptic.selection)

    _ = Text("Macro").monospacedNumbers()
    _ = Image(systemName: "star").hierarchicalSymbol()
    _ = Text("Button").floatingGlass(in: Capsule())
    _ = CompanionGlassGroup(spacing: Spacing.xs) { Text("Group") }
    _ = Text("Row").adaptiveTransition()
    _ = AdaptiveTransition()
    _ = FloatingGlassModifier(shape: Capsule())
}
