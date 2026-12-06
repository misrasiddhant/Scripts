import SwiftUI

/// The app's semantic colours. Text, backgrounds and separators use system colours; Saffron is the one brand accent.
///
/// Saffron (#E39B17) is 2.3:1 on white, so it is only a fill: the label on it is `onAccent`, and text or icons drawn
/// on a normal background use `accentText`, a darker (light mode) or lighter (dark mode) saffron that reaches 4.5:1.
enum CompanionColor {
    /// Specs for the Saffron fill of the primary action, the selected tab and the selected day.
    static let accentFillSpecs = ColorVariants(
        light: ColorSpec(hexValue: 0xE39B17),
        dark: ColorSpec(hexValue: 0xFFB640),
        increasedContrastLight: ColorSpec(hexValue: 0xE39B17),
        increasedContrastDark: ColorSpec(hexValue: 0xFFB640)
    )

    /// Specs for the label drawn on a Saffron fill: near-black in every appearance.
    static let onAccentSpecs = ColorVariants(
        light: ColorSpec(hexValue: 0x000000),
        dark: ColorSpec(hexValue: 0x000000),
        increasedContrastLight: ColorSpec(hexValue: 0x000000),
        increasedContrastDark: ColorSpec(hexValue: 0x000000)
    )

    /// Specs for Saffron text and icons on the normal background, at 4.5:1 or better.
    static let accentTextSpecs = ColorVariants(
        light: ColorSpec(hexValue: 0x8A5A00),
        dark: ColorSpec(hexValue: 0xFFB640),
        increasedContrastLight: ColorSpec(hexValue: 0x6B4300),
        increasedContrastDark: ColorSpec(hexValue: 0xFFC963)
    )

    /// The Saffron fill for the primary action, selected tab and selected day.
    @MainActor
    static var accent: Color {
        accentFillSpecs.color()
    }

    /// The label colour to draw on the Saffron fill.
    @MainActor
    static var onAccent: Color {
        onAccentSpecs.color()
    }

    /// The darker or lighter Saffron for text and icons on the normal background.
    @MainActor
    static var accentText: Color {
        accentTextSpecs.color()
    }

    /// The system secondary grouped background, used as the fill of a card.
    @MainActor
    static var cardBackground: Color {
        #if canImport(UIKit)
        return Color(uiColor: .secondarySystemGroupedBackground)
        #elseif canImport(AppKit)
        return Color(nsColor: .controlBackgroundColor)
        #else
        return Color.gray
        #endif
    }
}
