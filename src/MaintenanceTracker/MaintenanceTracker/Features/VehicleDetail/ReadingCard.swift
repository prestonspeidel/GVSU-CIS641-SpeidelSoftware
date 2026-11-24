//
//  ReadingCard.swift
//  MaintenanceTracker
//
//  The vehicle's current mileage or engine hours in large text, with an Update button.
//  Trailers don't have a reading, so they get a short note instead.
//

import SwiftUI

struct ReadingCard: View {
    let vehicle: Vehicle
    let onUpdate: () -> Void

    var body: some View {
        if vehicle.isTrailer {
            trailerNote
        } else {
            readingCard
        }
    }

    private var label: String {
        vehicle.usageUnit == .hours ? "Engine Hours" : "Odometer"
    }

    private var readingCard: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 4) {
                Text(label)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.secondary)

                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text(vehicle.currentReading.map { ReadingFormatter.number($0) } ?? "—")
                        .font(.system(.largeTitle, weight: .bold))
                        .monospacedDigit()
                    Text(vehicle.usageUnit.abbreviation)
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(.secondary)
                }

                Text(LastUpdatedText.text(for: vehicle.readingUpdatedAt))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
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
        .background(Theme.card, in: RoundedRectangle(cornerRadius: Theme.Radius.card))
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
                    .foregroundStyle(.secondary)
            }
            Spacer(minLength: 0)
        }
        .padding(18)
        .background(Theme.card, in: RoundedRectangle(cornerRadius: Theme.Radius.card))
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    VStack(spacing: 12) {
        ReadingCard(vehicle: .sample(), onUpdate: {})
        ReadingCard(vehicle: .sample(name: "Pontoon Trailer", type: .trailer, unit: .none, reading: nil), onUpdate: {})
    }
    .padding()
    .background(Theme.background)
}
