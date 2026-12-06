import CoreGraphics

/// The spacing scale in points. Every value sits on the 4-point grid and increases strictly.
enum Spacing {
    /// 4 pt, the tightest gap between related items (space.xxs).
    static let xxs: CGFloat = 4
    /// 8 pt (space.xs).
    static let xs: CGFloat = 8
    /// 12 pt (space.s).
    static let s: CGFloat = 12
    /// 16 pt (space.m).
    static let m: CGFloat = 16
    /// 20 pt, the screen edge margin (space.l).
    static let l: CGFloat = 20
    /// 24 pt (space.xl).
    static let xl: CGFloat = 24
    /// 32 pt (space.xxl).
    static let xxl: CGFloat = 32
    /// 48 pt, the largest gap in the scale (space.xxxl).
    static let xxxl: CGFloat = 48

    /// Every value of the scale in ascending order.
    static let scale: [CGFloat] = [xxs, xs, s, m, l, xl, xxl, xxxl]

    /// The horizontal margin between the screen edge and content, which is space.l.
    static let screenEdgeMargin: CGFloat = l
}
