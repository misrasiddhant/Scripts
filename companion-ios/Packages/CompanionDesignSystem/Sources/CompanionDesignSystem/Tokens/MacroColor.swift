import SwiftUI

/// The three macro colours, used only for the macro ring and bars. Each is a system colour.
enum MacroColor: CaseIterable, Sendable {
    /// Protein, system teal.
    case protein
    /// Carbohydrates, system indigo.
    case carbohydrates
    /// Fat, system orange.
    case fat

    /// The system colour for this macro.
    var color: Color {
        switch self {
        case .protein: return .teal
        case .carbohydrates: return .indigo
        case .fat: return .orange
        }
    }
}
