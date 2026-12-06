import SwiftUI

/// The SF Symbol weight that matches the text style beside it, so icons and text read at the same weight.
public func symbolWeight(for textStyle: Font.TextStyle) -> Font.Weight {
    switch textStyle {
    case .largeTitle: return .bold
    case .title, .title2, .title3, .headline: return .semibold
    default: return .regular
    }
}
