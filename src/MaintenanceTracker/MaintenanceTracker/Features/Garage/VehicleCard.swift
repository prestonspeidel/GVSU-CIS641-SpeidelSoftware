//
//  VehicleCard.swift
//  MaintenanceTracker
//
//  One vehicle in the Garage list: picture, name, reading, and year/make/model.
//  The reminder status pill gets added here once reminders are built.
//

import SwiftUI

struct VehicleCard: View {
    let vehicle: Vehicle
    var hasTrailer = false

    var body: some View {
        HStack(spacing: 14) {
            VehicleThumbnail(vehicle: vehicle)

            VStack(alignment: .leading, spacing: 2) {
                HStack(alignment: .firstTextBaseline) {
                    Text(vehicle.name)
                        .fontWeight(.semibold)
                    if hasTrailer {
                        TrailerTag()
                    }
                    Spacer(minLength: 8)
                    Text(ReadingFormatter.text(for: vehicle.currentReading, unit: vehicle.usageUnit))
                        .font(.subheadline.weight(.semibold))
                        .monospacedDigit()
                }

                if !vehicle.yearMakeModel.isEmpty {
                    Text(vehicle.yearMakeModel)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.card, in: RoundedRectangle(cornerRadius: Theme.Radius.card))
        .accessibilityElement(children: .combine)
        .accessibilityLabel(accessibilityText)
    }

    /// Read by VoiceOver as one sentence, e.g. "Truck, 2021 Ford F-150, 41,020 mi".
    private var accessibilityText: String {
        let parts = [
            vehicle.name,
            hasTrailer ? "with trailer" : "",
            vehicle.yearMakeModel,
            ReadingFormatter.text(for: vehicle.currentReading, unit: vehicle.usageUnit),
        ]
        return parts.filter { !$0.isEmpty }.joined(separator: ", ")
    }
}

/// The small "Trailer" label next to a boat's name.
private struct TrailerTag: View {
    var body: some View {
        Text("Trailer")
            .font(.caption.weight(.semibold))
            .padding(.horizontal, 7)
            .padding(.vertical, 1)
            .foregroundStyle(.tint)
            .background(Theme.accentTint, in: RoundedRectangle(cornerRadius: 7))
    }
}

#Preview {
    VStack(spacing: 10) {
        VehicleCard(vehicle: .sample(name: "Truck", type: .truck, reading: 41020, year: 2021, make: "Ford", model: "F-150", colorHex: "#2F5DA8"))
        VehicleCard(vehicle: .sample(name: "Pontoon", type: .boat, unit: .hours, reading: 420, year: 2020, make: "Bennington", model: "Pontoon"), hasTrailer: true)
    }
    .padding()
    .background(Theme.background)
    .environment(GarageStore.preview)
}
