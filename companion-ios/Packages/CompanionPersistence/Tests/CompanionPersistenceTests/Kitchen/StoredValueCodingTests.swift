import CompanionDomain
@testable import CompanionPersistence
import Testing

/// The helpers that turn lists and amounts into CloudKit-friendly stored values; pure functions, so no actor.
@Suite("Stored value coding")
struct StoredValueCodingTests {
    @Test("A list of strings survives encoding, whatever characters it holds")
    func stringListRoundTrip() {
        let values = [
            "plain", "comma, inside", "semi;colon", "pipe | bar", "line\nbreak", "tab\there", "\"quoted\"",
            "back\\slash", "slash/inside", "धनिया", "🌶️", "", " ",
        ]
        #expect(StoredStringList.decode(StoredStringList.encode(values)) == values)
    }

    @Test("The empty list is stored as the default text")
    func emptyListMatchesDefault() {
        #expect(StoredStringList.encode([]) == StoredStringList.emptyEncoded)
        #expect(StoredStringList.decode(StoredStringList.emptyEncoded).isEmpty)
    }

    @Test("Text that is not a JSON list of strings reads as an empty list")
    func malformedTextReadsAsEmpty() {
        #expect(StoredStringList.decode("").isEmpty)
        #expect(StoredStringList.decode("a,b").isEmpty)
        #expect(StoredStringList.decode("[1, 2]").isEmpty)
    }

    @Test(
        "An amount keeps its family and base amount",
        arguments: [
            AnyQuantity.mass(MassQuantity(grams: -150.5)),
            AnyQuantity.volume(VolumeQuantity(millilitres: 0.1)),
            AnyQuantity.count(CountQuantity(count: 3)),
        ]
    )
    func quantityRoundTrip(quantity: AnyQuantity) {
        let stored = StoredQuantity.quantity(baseAmount: quantity.baseAmount, familyRaw: quantity.family.rawValue)
        #expect(stored == quantity)
    }

    @Test("An unknown family reads as a count with the same base amount")
    func unknownFamilyFallsBack() {
        #expect(StoredQuantity.quantity(baseAmount: 2, familyRaw: "energy") == .count(CountQuantity(count: 2)))
    }
}
