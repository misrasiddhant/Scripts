import CoreGraphics

/// Corner radii in points.
public enum Radius {
    /// 20 pt, the corner radius of a card.
    public static let card: CGFloat = 20

    /// The radius of a shape nested in a container: the outer radius minus the padding between them.
    /// The result never goes below zero.
    public static func concentricRadius(outer: CGFloat, padding: CGFloat) -> CGFloat {
        max(0, outer - padding)
    }
}
