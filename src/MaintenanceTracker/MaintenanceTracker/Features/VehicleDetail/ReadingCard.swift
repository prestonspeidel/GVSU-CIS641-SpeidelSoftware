//
//  ReadingCard.swift
//  MaintenanceTracker
//
//  The vehicle's current mileage or engine hours in large text, with an Update button.
//  Trailers don't have a reading, so they get a short note instead.
//  Both show how much was spent this year.
//

import SwiftUI

struct ReadingCard: View {
    let vehicle: Vehicle
    let spentThisYear: Decimal
    let onUpdate: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            if vehicle.isTrailer {
                trailerNote
            } else {
                readingRow
            }
            Divider()
                .padding(.horizontal, 18)
            spentRow
        }
        .background(Theme.card, in: RoundedRectangle(cornerRadius: Theme.Radius.card))
    }

    private var spentRow: some View {
        HStack {
            Text("Spent this year")
                .foregroundStyle(Theme.secondaryText)
            Spacer()
            Text(MoneyFormatter.shortText(for: spentThisYear))
                .fontWeight(.semibold)
                .monospacedDigit()
        }
        .font(.subheadline)
        .padding(.horizontal, 18)
        .padding(.vertical, 12)
        .accessibilityElement(children: .combine)
    }

    private var label: String {
        vehicle.usageUnit == .hours ? "Engine Hours" : "Odometer"
    }

    private var readingRow: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 4) {
                Text(label)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Theme.secondaryText)

                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text(vehicle.currentReading.map { ReadingFormatter.number($0) } ?? "—")
                        .font(.system(.largeTitle, weight: .bold))
                        .monospacedDigit()
                    Text(vehicle.usageUnit.abbreviation)
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(Theme.secondaryText)
                }

                Text(LastUpdatedText.text(for: vehicle.readingUpdatedAt))
                    .font(.footnote)
                    .foregroundStyle(Theme.secondaryText)
            }
            .accessibilityElement(children: .combine)

            Spacer()

            Button(action: onUpdate) {
                Label("Update", systemImage: "pencil")
                    .font(.subheadline.weight(.semibold))
            }
            .buttonStyle(.bordered)
            .accessibilityLabel("Update \(label.lowercased())")
        }
        .padding(18)
    }

    private var trailerNote: some View {
        HStack(spacing: 12) {
            Image(systemName: "calendar")
                .font(.title3)
                .foregroundStyle(.tint)
            VStack(alignment: .leading, spacing: 2) {
                Text("Date-based reminders")
                    .fontWeight(.semibold)
                Text("Trailers don't track miles or hours.")
                    .font(.subheadline)
                    .foregroundStyle(Theme.secondaryText)
            }
            Spacer(minLength: 0)
        }
        .padding(18)
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    VStack(spacing: 12) {
        ReadingCard(vehicle: .sample(), spentThisYear: 640, onUpdate: {})
        ReadingCard(vehicle: .sample(name: "Pontoon Trailer", type: .trailer, unit: .none, reading: nil), spentThisYear: 85, onUpdate: {})
    }
    .padding()
    .background(Theme.background)
}
