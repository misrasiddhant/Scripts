import SwiftUI

/// Motion helper: the system's default motion normally, and cross-fades when Reduce Motion is on.
struct AdaptiveTransition: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// Applies the transition that matches the current Reduce Motion setting.
    func body(content: Content) -> some View {
        content.transition(AdaptiveTransition.transition(reduceMotion: reduceMotion))
    }

    /// The transition for a Reduce Motion setting: a cross-fade when on, otherwise a scale with a fade.
    static func transition(reduceMotion: Bool) -> AnyTransition {
        if reduceMotion {
            return AnyTransition.opacity
        }
        return AnyTransition.scale.combined(with: AnyTransition.opacity)
    }

    /// The animation for a Reduce Motion setting: a fade when on, otherwise the system default spring.
    static func animation(reduceMotion: Bool) -> Animation {
        if reduceMotion {
            return Animation.easeOut
        }
        return Animation.default
    }
}

extension View {
    /// Applies `AdaptiveTransition`, which cross-fades instead of moving when Reduce Motion is on.
    func adaptiveTransition() -> some View {
        modifier(AdaptiveTransition())
    }
}
