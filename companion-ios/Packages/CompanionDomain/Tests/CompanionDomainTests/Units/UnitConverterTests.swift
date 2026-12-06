@testable import CompanionDomain
import Testing

private let tolerance = 1e-9

/// Compares two numbers with a tolerance that grows with their size.
private func isClose(_ first: Double, _ second: Double) -> Bool {
    abs(first - second) <= tolerance * max(1, abs(first), abs(second))
}

/// Values used for round trips: zero, tiny, typical, huge and negative.
private let sampleAmounts: [Double] = [
    0, 0.000_001, 0.25, 1, 3.7, 12, 99.99, 250, 1000, 54_321.123, 1_000_000, 1e12, -1, -250.5, -1e9,
]

@Suite("UnitConverter")
struct UnitConverterTests {
    private let converter = UnitConverter()

    @Test("Converting 1 kg to grams gives 1000")
    func kilogramsToGrams() {
        #expect(converter.mass(1, in: .kilograms).grams == 1000)
    }

    @Test("Converting 1500 grams to kilograms gives 1.5")
    func gramsToKilograms() {
        #expect(converter.amount(of: MassQuantity(grams: 1500), in: .kilograms) == 1.5)
    }

    @Test("Converting 2 litres to millilitres gives 2000")
    func litresToMillilitres() {
        #expect(converter.volume(2, in: .litres).millilitres == 2000)
    }

    @Test("Converting 250 millilitres to litres gives 0.25")
    func millilitresToLitres() {
        #expect(converter.amount(of: VolumeQuantity(millilitres: 250), in: .litres) == 0.25)
    }

    @Test("Converting 1 teaspoon to millilitres gives 5")
    func teaspoonToMillilitres() {
        #expect(converter.volume(1, in: .teaspoons).millilitres == 5)
    }

    @Test("Converting 1 tablespoon to millilitres gives 15")
    func tablespoonToMillilitres() {
        #expect(converter.volume(1, in: .tablespoons).millilitres == 15)
    }

    @Test("Converting 1 cup to millilitres gives 240")
    func cupToMillilitres() {
        #expect(converter.volume(1, in: .cups).millilitres == 240)
    }

    @Test("Converting 120 millilitres to cups gives 0.5")
    func millilitresToCups() {
        #expect(converter.amount(of: VolumeQuantity(millilitres: 120), in: .cups) == 0.5)
    }

    @Test("Converting 30 millilitres to tablespoons gives 2")
    func millilitresToTablespoons() {
        #expect(converter.amount(of: VolumeQuantity(millilitres: 30), in: .tablespoons) == 2)
    }

    @Test("Converting zero in any unit gives zero")
    func zeroStaysZero() {
        for unit in MassUnit.allCases {
            #expect(converter.mass(0, in: unit).grams == 0)
        }
        for unit in VolumeUnit.allCases {
            #expect(converter.volume(0, in: unit).millilitres == 0)
        }
    }

    @Test("Converting a mass to a unit and back is lossless within tolerance")
    func massRoundTrip() {
        for unit in MassUnit.allCases {
            for amount in sampleAmounts {
                let stored = converter.mass(amount, in: unit)
                #expect(isClose(converter.amount(of: stored, in: unit), amount))
            }
        }
    }

    @Test("Converting a volume to a unit and back is lossless within tolerance")
    func volumeRoundTrip() {
        for unit in VolumeUnit.allCases {
            for amount in sampleAmounts {
                let stored = converter.volume(amount, in: unit)
                #expect(isClose(converter.amount(of: stored, in: unit), amount))
            }
        }
    }

    @Test("Converting 3 cups to litres and back gives 720 millilitres")
    func chainedVolumeConversion() {
        let cups = converter.volume(3, in: .cups)
        let litres = converter.amount(of: cups, in: .litres)
        #expect(isClose(converter.volume(litres, in: .litres).millilitres, 720))
    }

    @Test("A negative amount keeps its sign when converted")
    func negativeAmountsKeepSign() {
        #expect(converter.mass(-2, in: .kilograms).grams == -2000)
        #expect(converter.volume(-1, in: .cups).millilitres == -240)
    }

    @Test("A very small amount is not rounded away by conversion")
    func verySmallAmount() {
        #expect(isClose(converter.mass(0.000_001, in: .kilograms).grams, 0.001))
    }

    @Test("A very large amount converts without losing precision beyond tolerance")
    func veryLargeAmount() {
        #expect(isClose(converter.mass(1e12, in: .kilograms).grams, 1e15))
    }

    @Test("Converting 250 millilitres of water at 1 gram per millilitre gives 250 grams")
    func waterVolumeToMass() {
        let mass = converter.mass(of: VolumeQuantity(millilitres: 250), gramsPerMillilitre: 1)
        #expect(mass == MassQuantity(grams: 250))
    }

    @Test("Converting 1 cup of flour at 0.53 grams per millilitre gives 127.2 grams")
    func flourCupToMass() throws {
        let mass = try #require(converter.mass(of: converter.volume(1, in: .cups), gramsPerMillilitre: 0.53))
        #expect(isClose(mass.grams, 127.2))
    }

    @Test("Converting 920 grams of oil at 0.92 grams per millilitre gives 1 litre")
    func oilMassToVolume() throws {
        let volume = try #require(converter.volume(of: MassQuantity(grams: 920), gramsPerMillilitre: 0.92))
        #expect(isClose(volume.litres, 1))
    }

    @Test("Converting volume to mass and back with a density is lossless within tolerance")
    func densityRoundTrip() throws {
        let densities: [Double] = [0.1, 0.53, 0.92, 1, 1.42, 19.3]
        for density in densities {
            for amount in sampleAmounts {
                let volume = VolumeQuantity(millilitres: amount)
                let mass = try #require(converter.mass(of: volume, gramsPerMillilitre: density))
                let back = try #require(converter.volume(of: mass, gramsPerMillilitre: density))
                #expect(isClose(back.millilitres, amount))
            }
        }
    }

    @Test("A density of zero or less is refused")
    func invalidDensity() {
        let volume = VolumeQuantity(millilitres: 100)
        let mass = MassQuantity(grams: 100)
        #expect(converter.mass(of: volume, gramsPerMillilitre: 0) == nil)
        #expect(converter.mass(of: volume, gramsPerMillilitre: -1) == nil)
        #expect(converter.volume(of: mass, gramsPerMillilitre: 0) == nil)
        #expect(converter.volume(of: mass, gramsPerMillilitre: -0.5) == nil)
    }

    @Test("Rounding 1.1 cups to the spoon and cup step gives 1.0")
    func roundsToQuarter() {
        #expect(converter.rounded(1.1, toStep: UnitConstants.spoonAndCupRoundingStep) == 1.0)
        #expect(converter.rounded(1.2, toStep: UnitConstants.spoonAndCupRoundingStep) == 1.25)
    }

    @Test("Rounding with a step of zero leaves the amount unchanged")
    func zeroStepLeavesAmount() {
        #expect(converter.rounded(1.234, toStep: 0) == 1.234)
    }

    @Test("Displaying 1234.6 grams rounds to whole grams")
    func displayGrams() {
        #expect(converter.displayAmount(of: MassQuantity(grams: 1234.6), in: .grams) == 1235)
    }

    @Test("Displaying 1234 grams in kilograms rounds to 1.23")
    func displayKilograms() {
        #expect(isClose(converter.displayAmount(of: MassQuantity(grams: 1234), in: .kilograms), 1.23))
    }

    @Test("Displaying 100 millilitres in cups rounds to the nearest quarter")
    func displayCups() {
        #expect(converter.displayAmount(of: VolumeQuantity(millilitres: 100), in: .cups) == 0.5)
    }

    @Test("Displaying negative 1234.6 grams rounds to negative 1235")
    func displayNegative() {
        #expect(converter.displayAmount(of: MassQuantity(grams: -1234.6), in: .grams) == -1235)
    }
}
