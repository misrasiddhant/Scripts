@testable import CompanionDomain
import Testing

// Mixed-unit addition does not compile, so it cannot be a test. For example, these lines are rejected:
//     let mixed = MassQuantity(grams: 500) + VolumeQuantity(millilitres: 250)
// because `+` needs two quantities of the same `Kind`. See the doc comment on `Quantity` in Quantity.swift.

@Suite("Quantity")
struct QuantityTests {
    @Test("Creating a mass from 500 grams stores 500 grams")
    func gramsInitialiser() {
        #expect(MassQuantity(grams: 500).grams == 500)
    }

    @Test("Creating a mass from 0.5 kilograms stores 500 grams")
    func kilogramsInitialiser() {
        #expect(MassQuantity(kilograms: 0.5).grams == 500)
    }

    @Test("Creating a volume from 1.5 litres stores 1500 millilitres")
    func litresInitialiser() {
        #expect(VolumeQuantity(litres: 1.5).millilitres == 1500)
    }

    @Test("Creating a volume from 250 millilitres stores 250 millilitres")
    func millilitresInitialiser() {
        #expect(VolumeQuantity(millilitres: 250).millilitres == 250)
    }

    @Test("Creating a count of 3 stores 3")
    func countInitialiser() {
        #expect(CountQuantity(count: 3).count == 3)
    }

    @Test("A mass of 2500 grams reads back as 2.5 kilograms")
    func kilogramsAccessor() {
        #expect(MassQuantity(grams: 2500).kilograms == 2.5)
    }

    @Test("Adding 200 grams to 300 grams gives 500 grams")
    func addition() {
        #expect(MassQuantity(grams: 200) + MassQuantity(grams: 300) == MassQuantity(grams: 500))
    }

    @Test("Subtracting 300 grams from 200 grams gives negative 100 grams")
    func subtractionCanBeNegative() {
        #expect((MassQuantity(grams: 200) - MassQuantity(grams: 300)).grams == -100)
    }

    @Test("Scaling 250 millilitres by 2 gives 500 millilitres")
    func scaling() {
        #expect((VolumeQuantity(millilitres: 250) * 2).millilitres == 500)
    }

    @Test("Negating 5 grams gives negative 5 grams and zero is the neutral sum")
    func negationAndZero() {
        #expect((-MassQuantity(grams: 5)).grams == -5)
        #expect(MassQuantity(grams: 5) + .zero == MassQuantity(grams: 5))
    }

    @Test("Adding in place accumulates a total")
    func compoundAddition() {
        var total = CountQuantity.zero
        total += CountQuantity(count: 2)
        total += CountQuantity(count: 3)
        #expect(total.count == 5)
    }

    @Test("Equal quantities are equal and hash the same")
    func equalityAndHashing() {
        let first = MassQuantity(grams: 1000)
        let second = MassQuantity(kilograms: 1)
        #expect(first == second)
        #expect(first.hashValue == second.hashValue)
        #expect(Set([first, second]).count == 1)
    }

    @Test("Different quantities are not equal")
    func inequality() {
        #expect(MassQuantity(grams: 1) != MassQuantity(grams: 2))
    }

    @Test("Smaller quantities sort before larger ones")
    func ordering() {
        #expect(MassQuantity(grams: 1) < MassQuantity(grams: 2))
    }
}
