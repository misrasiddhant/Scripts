import Foundation
@testable import CompanionDesignSystem
import Testing

/// Literal patterns that must not appear in the design system outside the Tokens folder.
private let forbiddenPatterns: [String] = [
    #"\.font\(\.system\(size"#,
    #"Color\(red:"#,
    #"Color\(white:"#,
    #"\.padding\(\s*[0-9]"#,
    #"\.padding\([^)]*,\s*[0-9]"#,
    #"cornerRadius:\s*[0-9]"#,
    #"UIColor\(red"#,
    #"\.frame\(width:\s*[0-9]"#,
]

@Test("No literal sizes, colours or fonts outside the Tokens folder")
func noLiteralSizesColoursOrFontsOutsideTokens() throws {
    // This file is .../Tests/CompanionDesignSystemTests/Tokens/TokenLintTests.swift; four levels up is the package.
    let packageRoot = URL(fileURLWithPath: #filePath)
        .deletingLastPathComponent()
        .deletingLastPathComponent()
        .deletingLastPathComponent()
        .deletingLastPathComponent()
    let sourceRoot = packageRoot.appendingPathComponent("Sources/CompanionDesignSystem")

    let expressions = try forbiddenPatterns.map { try NSRegularExpression(pattern: $0) }
    var scannedFiles = 0
    var violations: [String] = []

    let enumerator = FileManager.default.enumerator(at: sourceRoot, includingPropertiesForKeys: nil)
    while let url = enumerator?.nextObject() as? URL {
        guard url.pathExtension == "swift", !url.pathComponents.contains("Tokens") else { continue }
        scannedFiles += 1
        let text = try String(contentsOf: url, encoding: .utf8)
        for (index, line) in text.components(separatedBy: "\n").enumerated() {
            let range = NSRange(location: 0, length: line.utf16.count)
            for expression in expressions where expression.firstMatch(in: line, range: range) != nil {
                violations.append("\(url.lastPathComponent):\(index + 1): \(line)")
            }
        }
    }

    #expect(scannedFiles > 0, "The lint found no source files outside Tokens to scan")
    #expect(violations.isEmpty, "Literal sizes, colours or fonts outside Tokens: \(violations)")
}
