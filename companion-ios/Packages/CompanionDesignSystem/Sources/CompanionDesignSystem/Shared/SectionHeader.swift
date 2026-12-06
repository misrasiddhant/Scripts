import SwiftUI

/// A section title in Footnote, sentence case and secondary colour, with 8 pt to the content below it.
///
/// States: default shows the title; the header never has pressed, disabled, empty, loading or error states.
/// Use `SectionHeader.sectionSpacing` (32 pt) between sections.
public struct SectionHeader: View {
    /// The gap between a header and its content, which is `Spacing.xs`.
    public static let contentSpacing: CGFloat = Spacing.xs
    /// The gap between two sections, which is `Spacing.xxl`.
    public static let sectionSpacing: CGFloat = Spacing.xxl

    private let title: String

    /// Creates a header; write the title in sentence case.
    public init(_ title: String) {
        self.title = title
    }

    /// The title, with the gap to the content below it.
    public var body: some View {
        Text(title)
            .font(TextStyleToken.sectionHeader.font)
            .foregroundStyle(Color.secondary)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.bottom, SectionHeader.contentSpacing)
            .accessibilityElement(children: .combine)
            .accessibilityLabel(title)
            .accessibilityAddTraits(.isHeader)
    }
}

#Preview("Section header, default") {
    VStack(spacing: SectionHeader.sectionSpacing) {
        VStack {
            SectionHeader("Today's meals")
            CardContainer { Text("Lunch") }
        }
        VStack {
            SectionHeader("Snacks")
            CardContainer { Text("Apple") }
        }
    }
    .padding(Spacing.l)
}

#Preview("Section header, AX5") {
    VStack {
        SectionHeader("Today's meals")
        CardContainer { Text("Lunch") }
    }
    .padding(Spacing.l)
    .environment(\.dynamicTypeSize, .accessibility5)
}

#Preview("Section header, dark") {
    VStack {
        SectionHeader("Today's meals")
        CardContainer { Text("Lunch") }
    }
    .padding(Spacing.l)
    .preferredColorScheme(.dark)
}
