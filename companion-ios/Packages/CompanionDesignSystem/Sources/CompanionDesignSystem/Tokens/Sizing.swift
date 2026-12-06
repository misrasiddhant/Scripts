import CoreGraphics

/// Fixed component sizes and insets in points.
public enum Sizing {
    /// 44 pt, the minimum height of a list row.
    public static let listRowMinimumHeight: CGFloat = 44
    /// 16 pt, the horizontal padding inside a list row.
    public static let listRowHorizontalPadding: CGFloat = Spacing.m
    /// 12 pt, the vertical padding inside a list row.
    public static let listRowVerticalPadding: CGFloat = Spacing.s
    /// 16 pt, the padding inside a card.
    public static let cardPadding: CGFloat = Spacing.m
    /// 44 pt, the minimum width and height of any touch target.
    public static let touchTargetMinimum: CGFloat = 44
    /// 56 pt, the diameter of the floating Add button.
    public static let floatingAddButtonDiameter: CGFloat = 56
    /// 48 pt, the size of the SF Symbol in an empty state.
    public static let emptyStateSymbolSize: CGFloat = 48
    /// 16 pt, the inset of sheet content.
    public static let sheetContentInset: CGFloat = Spacing.m
    /// 672 pt, the widest readable text column on Mac and iPad.
    public static let readableTextWidthMaximum: CGFloat = 672
}
