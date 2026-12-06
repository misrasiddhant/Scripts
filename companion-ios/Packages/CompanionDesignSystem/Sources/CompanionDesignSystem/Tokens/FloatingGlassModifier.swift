import SwiftUI

/// Applies system Liquid Glass to one control of the floating navigation layer.
///
/// Glass is for the floating layer only: the tab bar, toolbars, sheets, menus, the floating Add button and Siri
/// result snippets. Never put it on list rows, cards, forms, macro charts or text-heavy surfaces. Glass never sits
/// on glass; group glass controls in a `CompanionGlassGroup`. Use system glass only, with no custom blur, gradient or
/// shadow. Reduce Transparency is handled by the system, so no code is needed for it.
public struct FloatingGlassModifier<GlassShape: Shape>: ViewModifier {
    /// The shape of the glass surface.
    public let shape: GlassShape

    /// Creates the modifier for the given glass shape.
    public init(shape: GlassShape) {
        self.shape = shape
    }

    /// Wraps the content in regular system glass of the given shape.
    public func body(content: Content) -> some View {
        content.glassEffect(.regular, in: shape)
    }
}

extension View {
    /// Applies system glass to a floating navigation control. Glass is for the floating layer only, never for content.
    public func floatingGlass<GlassShape: Shape>(in shape: GlassShape) -> some View {
        modifier(FloatingGlassModifier(shape: shape))
    }
}
