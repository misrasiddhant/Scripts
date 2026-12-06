import SwiftUI

/// Groups floating glass controls in one `GlassEffectContainer`, so they share one glass surface and blend together.
///
/// Use it only for the floating navigation layer (see `FloatingGlassModifier`). Glass never sits on glass, and a
/// group never goes on content such as list rows, cards, forms, charts or text.
public struct CompanionGlassGroup<Content: View>: View {
    /// The distance at which neighbouring glass shapes blend, in points.
    public let spacing: CGFloat
    /// The grouped floating controls.
    public let content: Content

    /// Creates a glass group whose members blend within the given spacing.
    public init(spacing: CGFloat = Spacing.xs, @ViewBuilder content: () -> Content) {
        self.spacing = spacing
        self.content = content()
    }

    /// Lays the controls out inside one glass container.
    public var body: some View {
        GlassEffectContainer(spacing: spacing) {
            content
        }
    }
}
