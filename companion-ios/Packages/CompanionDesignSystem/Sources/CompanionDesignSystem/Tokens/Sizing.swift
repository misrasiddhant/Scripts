import CoreGraphics

/// Fixed component sizes and insets in points.
enum Sizing {
    /// 44 pt, the minimum height of a list row.
    static let listRowMinimumHeight: CGFloat = 44
    /// 16 pt, the horizontal padding inside a list row.
    static let listRowHorizontalPadding: CGFloat = Spacing.m
    /// 12 pt, the vertical padding inside a list row.
    static let listRowVerticalPadding: CGFloat = Spacing.s
    /// 16 pt, the padding inside a card.
    static let cardPadding: CGFloat = Spacing.m
    /// 44 pt, the minimum width and height of any touch target.
    static let touchTargetMinimum: CGFloat = 44
    /// 56 pt, the diameter of the floating Add button.
    static let floatingAddButtonDiameter: CGFloat = 56
    /// 16 pt, the inset of sheet content.
    static let sheetContentInset: CGFloat = Spacing.m
    /// 672 pt, the widest readable text column on Mac and iPad.
    static let readableTextWidthMaximum: CGFloat = 672
}
