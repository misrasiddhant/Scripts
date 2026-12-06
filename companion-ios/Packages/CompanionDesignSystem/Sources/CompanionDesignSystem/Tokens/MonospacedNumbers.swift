import SwiftUI

extension Text {
    /// Uses monospaced digits, so changing numbers (grams, kcal, counts) do not shift the layout.
    func monospacedNumbers() -> Text {
        monospacedDigit()
    }
}
