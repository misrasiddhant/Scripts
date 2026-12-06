import Foundation

/// An sRGB colour as plain data, so WCAG contrast can be computed and tested without UIKit or AppKit.
public struct ColorSpec: Equatable, Sendable {
    /// Red component from 0 to 1.
    public let red: Double
    /// Green component from 0 to 1.
    public let green: Double
    /// Blue component from 0 to 1.
    public let blue: Double

    /// Creates a colour from sRGB components between 0 and 1.
    public init(red: Double, green: Double, blue: Double) {
        self.red = red
        self.green = green
        self.blue = blue
    }

    /// Creates a colour from a 24-bit RGB value such as 0xE39B17.
    public init(hexValue: UInt32) {
        self.red = Double((hexValue >> 16) & 0xFF) / 255
        self.green = Double((hexValue >> 8) & 0xFF) / 255
        self.blue = Double(hexValue & 0xFF) / 255
    }

    /// The WCAG 2 relative luminance of the colour, from 0 (black) to 1 (white).
    public var relativeLuminance: Double {
        0.2126 * ColorSpec.linearized(red) + 0.7152 * ColorSpec.linearized(green) + 0.0722 * ColorSpec.linearized(blue)
    }

    /// The WCAG 2 contrast ratio against another colour, from 1 to 21.
    public func contrastRatio(against other: ColorSpec) -> Double {
        let lighter = max(relativeLuminance, other.relativeLuminance)
        let darker = min(relativeLuminance, other.relativeLuminance)
        return (lighter + 0.05) / (darker + 0.05)
    }

    /// Converts one sRGB component to linear light as defined by WCAG 2.
    private static func linearized(_ component: Double) -> Double {
        if component <= 0.03928 {
            return component / 12.92
        }
        return pow((component + 0.055) / 1.055, 2.4)
    }
}
