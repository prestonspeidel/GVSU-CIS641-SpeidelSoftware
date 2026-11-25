//
//  RecordFormSections.swift
//  MaintenanceTracker
//
//  The fields of the Log Service form: title with quick-pick chips, date, reading, cost, notes.
//

import SwiftUI

struct RecordFormSections: View {
    @Binding var draft: RecordDraft
    let vehicle: Vehicle
    /// Set when editing, so the record isn't compared against itself in the typo check.
    let existingRecord: MaintenanceRecord?

    @Environment(GarageStore.self) private var garage

    private var recentTitles: [String] {
        RecentTitles.titles(from: garage.records(for: vehicle))
    }

    var body: some View {
        Section {
            TextField("What did you do?", text: $draft.title)
                .accessibilityLabel("Title")
            if !recentTitles.isEmpty {
                TitleChips(titles: recentTitles, selection: $draft.title)
            }
        } header: {
            SectionTitle("Title")
        } footer: {
            if !draft.title.isEmpty, let titleError = draft.titleError {
                Text(titleError)
                    .foregroundStyle(Theme.red)
            }
        }

        Section {
            DatePicker("Date", selection: $draft.date, in: ...Date.now, displayedComponents: .date)

            if draft.tracksReading {
                LabeledContent(vehicle.usageUnit == .hours ? "Engine Hours" : "Mileage") {
                    HStack(spacing: 4) {
                        TextField("Optional", text: $draft.readingText)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                        Text(vehicle.usageUnit.abbreviation)
                            .foregroundStyle(Theme.secondaryText)
                    }
                }
            }

            LabeledContent("Cost") {
                TextField("0.00", text: $draft.costText)
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.trailing)
            }
        } footer: {
            detailsFooter
        }

        Section {
            TextField("Brand, part numbers, shop…", text: $draft.notes, axis: .vertical)
                .lineLimit(3...8)
                .accessibilityLabel("Notes")
        } header: {
            SectionTitle("Notes")
        }
    }

    @ViewBuilder
    private var detailsFooter: some View {
        if let readingError = draft.readingError {
            Text(readingError)
                .foregroundStyle(Theme.red)
        } else if let costError = draft.costError {
            Text(costError)
                .foregroundStyle(Theme.red)
        } else if let earlierRecord = earlierRecordWithHigherReading {
            let earlierReading = ReadingFormatter.text(for: earlierRecord.reading, unit: vehicle.usageUnit)
            Text("Lower than the \(earlierReading) logged on \(ServiceDate.displayText(for: earlierRecord.serviceDate)). Check for a typo.")
                .foregroundStyle(Theme.orange)
        }
    }

    private var earlierRecordWithHigherReading: MaintenanceRecord? {
        guard let reading = draft.reading else {
            return nil
        }
        let otherRecords = garage.records(for: vehicle).filter { $0.id != existingRecord?.id }
        return ReadingCheck.earlierRecordWithHigherReading(
            than: reading,
            on: ServiceDate.string(from: draft.date),
            in: otherRecords
        )
    }
}
