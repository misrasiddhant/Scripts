import SwiftUI

/// A role in the type scale, mapped to a Dynamic Type text style. Fixed point sizes are never used.
public enum TextStyleToken: CaseIterable, Sendable {
    /// Screen titles, Large Title.
    case screenTitle
    /// Dish name, Title 3.
    case dishName
    /// Card and row titles, Headline.
    case cardTitle
    /// Ingredient lines and form values, Body.
    case bodyText
    /// Secondary details, Subheadline.
    case secondaryDetail
    /// Section headers in sentence case, secondary colour, Footnote.
    case sectionHeader
    /// Macro labels and units, Caption 1.
    case macroLabel

    /// The Dynamic Type style this role uses.
    public var textStyle: Font.TextStyle {
        switch self {
        case .screenTitle: return .largeTitle
        case .dishName: return .title3
        case .cardTitle: return .headline
        case .bodyText: return .body
        case .secondaryDetail: return .subheadline
        case .sectionHeader: return .footnote
        case .macroLabel: return .caption
        }
    }

    /// The system font for this role, scaled by Dynamic Type.
    public var font: Font {
        Font.system(textStyle)
    }
}
