//
//  RecordRow.swift
//  MaintenanceTracker
//
//  One service in the History tab: title and cost, then date and reading, then a notes preview.
//

import SwiftUI

struct RecordRow: View {
    let record: MaintenanceRecord
    let unit: UsageUnit

    private var dateAndReading: String {
        let date = ServiceDate.displayText(for: record.serviceDate)
        let reading = ReadingFormatter.text(for: record.reading, unit: unit)
        return reading.isEmpty ? date : "\(date) · \(reading)"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            HStack(alignment: .firstTextBaseline) {
                Text(record.title)
                    .fontWeight(.semibold)
                Spacer(minLength: 8)
                if let cost = record.cost {
                    Text(MoneyFormatter.text(for: cost))
                        .fontWeight(.semibold)
                        .monospacedDigit()
                }
            }

            Text(dateAndReading)
                .font(.subheadline)
                .foregroundStyle(Theme.secondaryText)

            if let notes = record.notes {
                Text(notes)
                    .font(.subheadline)
                    .foregroundStyle(Theme.secondaryText)
                    .lineLimit(1)
            }
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    RecordRow(record: .sample(), unit: .miles)
        .background(Theme.card)
        .padding()
}
