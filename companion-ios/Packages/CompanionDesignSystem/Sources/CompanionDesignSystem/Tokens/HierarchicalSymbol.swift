import SwiftUI

extension View {
    /// Renders SF Symbols in hierarchical mode, so one colour gives the symbol its depth without extra colours.
    public func hierarchicalSymbol() -> some View {
        symbolRenderingMode(.hierarchical)
    }
}
