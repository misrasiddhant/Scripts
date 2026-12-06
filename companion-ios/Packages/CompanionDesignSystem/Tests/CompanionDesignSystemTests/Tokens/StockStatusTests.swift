@testable import CompanionDesignSystem
import Testing

@Test("Every stock status has a word and an SF Symbol name")
func everyStockStatusHasWordAndSymbol() {
    for status in StockStatus.allCases {
        #expect(!status.word.isEmpty, "\(status) has no word")
        #expect(!status.symbolName.isEmpty, "\(status) has no symbol")
    }
}

@Test("Stock status words are distinct so the state never relies on colour alone")
func stockStatusWordsAreDistinct() {
    let words = StockStatus.allCases.map { $0.word }
    #expect(Set(words).count == StockStatus.allCases.count)
}

@Test("Stock status symbols are distinct")
func stockStatusSymbolsAreDistinct() {
    let symbols = StockStatus.allCases.map { $0.symbolName }
    #expect(Set(symbols).count == StockStatus.allCases.count)
}
