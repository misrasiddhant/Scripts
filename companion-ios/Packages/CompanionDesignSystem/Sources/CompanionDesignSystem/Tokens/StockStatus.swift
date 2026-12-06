import SwiftUI

/// The stock state of a pantry item. Each state has a system colour, an SF Symbol and a word,
/// so colour is never the only signal.
public enum StockStatus: CaseIterable, Sendable {
    /// Enough in stock: green.
    case have
    /// Running low: yellow.
    case low
    /// None left: red.
    case out

    /// The system colour for this state.
    public var color: Color {
        switch self {
        case .have: return .green
        case .low: return .yellow
        case .out: return .red
        }
    }

    /// The SF Symbol name shown with this state.
    public var symbolName: String {
        switch self {
        case .have: return "checkmark.circle.fill"
        case .low: return "exclamationmark.triangle.fill"
        case .out: return "xmark.circle.fill"
        }
    }

    /// The word shown with this state.
    public var word: String {
        switch self {
        case .have: return "Have"
        case .low: return "Low"
        case .out: return "Out"
        }
    }
}
