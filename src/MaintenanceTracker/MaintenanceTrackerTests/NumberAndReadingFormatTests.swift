//
//  NumberAndReadingFormatTests.swift
//  MaintenanceTrackerTests
//
//  Reading typed numbers and showing readings like "85,214 mi".
//

import Foundation
import Testing
@testable import MaintenanceTracker

@MainActor
struct NumberAndReadingFormatTests {
    let us = Locale(identifier: "en_US")
    let germany = Locale(identifier: "de_DE")

    @Test func parsesCommonFormats() {
        #expect(NumberInput.parse("85214", locale: us) == 85214)
        #expect(NumberInput.parse("85,214", locale: us) == 85214)
        #expect(NumberInput.parse("420.5", locale: us) == 420.5)
        #expect(NumberInput.parse("$65.00", locale: us) == 65)
        #expect(NumberInput.parse(" 1 200 ", locale: us) == 1200)
    }

    @Test func parsesOtherRegionsFormats() {
        #expect(NumberInput.parse("85.214", locale: germany) == 85214)
        #expect(NumberInput.parse("420,5", locale: germany) == 420.5)
    }

    @Test func rejectsTextThatIsNotANumber() {
        #expect(NumberInput.parse("", locale: us) == nil)
        #expect(NumberInput.parse("abc", locale: us) == nil)
        #expect(NumberInput.parse("inf", locale: us) == nil)
    }

    @Test func formatsReadingsWithUnits() {
        #expect(ReadingFormatter.text(for: 85214, unit: .miles, locale: us) == "85,214 mi")
        #expect(ReadingFormatter.text(for: 420, unit: .hours, locale: us) == "420 hrs")
        #expect(ReadingFormatter.text(for: 420.5, unit: .hours, locale: us) == "420.5 hrs")
        #expect(ReadingFormatter.text(for: 12000, unit: .kilometers, locale: us) == "12,000 km")
    }

    @Test func trailersShowNoReading() {
        #expect(ReadingFormatter.text(for: nil, unit: .none, locale: us) == "")
    }
}
