import SwiftUI

extension Text {
    /// Uses monospaced digits, so changing numbers (grams, kcal, counts) do not shift the layout.
    public func monospacedNumbers() -> Text {
        monospacedDigit()
    }
}
