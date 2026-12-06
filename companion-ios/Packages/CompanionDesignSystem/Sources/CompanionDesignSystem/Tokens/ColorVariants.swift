import SwiftUI

/// One colour in the four appearances the app supports: light, dark, and each with Increase Contrast.
struct ColorVariants: Equatable, Sendable {
    /// The colour in light appearance.
    let light: ColorSpec
    /// The colour in dark appearance.
    let dark: ColorSpec
    /// The colour in light appearance with Increase Contrast on.
    let increasedContrastLight: ColorSpec
    /// The colour in dark appearance with Increase Contrast on.
    let increasedContrastDark: ColorSpec

    /// Returns the spec for one appearance.
    func spec(darkAppearance: Bool, increasedContrast: Bool) -> ColorSpec {
        switch (darkAppearance, increasedContrast) {
        case (false, false): return light
        case (true, false): return dark
        case (false, true): return increasedContrastLight
        case (true, true): return increasedContrastDark
        }
    }

    /// A SwiftUI colour that resolves to the matching spec whenever the appearance changes.
    @MainActor
    func color() -> Color {
        #if canImport(UIKit)
        let uiColor = UIColor(dynamicProvider: { traits in
            let spec = self.spec(
                darkAppearance: traits.userInterfaceStyle == .dark,
                increasedContrast: traits.accessibilityContrast == .high
            )
            return UIColor(red: CGFloat(spec.red), green: CGFloat(spec.green), blue: CGFloat(spec.blue), alpha: 1)
        })
        return Color(uiColor: uiColor)
        #elseif canImport(AppKit)
        let nsColor = NSColor(name: nil, dynamicProvider: { appearance in
            let name = appearance.bestMatch(from: [
                .aqua, .darkAqua, .accessibilityHighContrastAqua, .accessibilityHighContrastDarkAqua,
            ])
            let isDark = name == .darkAqua || name == .accessibilityHighContrastDarkAqua
            let isHighContrast = name == .accessibilityHighContrastAqua || name == .accessibilityHighContrastDarkAqua
            let spec = self.spec(darkAppearance: isDark, increasedContrast: isHighContrast)
            return NSColor(
                srgbRed: CGFloat(spec.red),
                green: CGFloat(spec.green),
                blue: CGFloat(spec.blue),
                alpha: 1
            )
        })
        return Color(nsColor: nsColor)
        #else
        return Color(red: light.red, green: light.green, blue: light.blue)
        #endif
    }
}
