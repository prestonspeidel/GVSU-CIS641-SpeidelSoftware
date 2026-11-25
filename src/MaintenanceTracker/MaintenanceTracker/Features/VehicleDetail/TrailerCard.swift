//
//  TrailerCard.swift
//  MaintenanceTracker
//
//  Shown on a boat's detail screen. Opens the boat's trailer (mockup 6a),
//  or offers to add one if the boat doesn't have a trailer yet (mockup 6c).
//

import SwiftUI

struct TrailerCard: View {
    let trailer: Vehicle?
    /// e.g. "2 reminders · Next: Bearing Grease, Apr 1"
    var reminderSummary: String?
    let onAddTrailer: () -> Void

    var body: some View {
        if let trailer {
            NavigationLink(value: trailer.id) {
                row(title: trailer.name, subtitle: reminderSummary ?? "No reminders yet", icon: VehicleSymbol.trailer.image, showsChevron: true)
            }
            .buttonStyle(.plain)
        } else {
            Button(action: onAddTrailer) {
                row(title: "Add Trailer", subtitle: "Track bearings, tires and registration", icon: Image(systemName: "plus"), showsChevron: false)
            }
            .buttonStyle(.plain)
        }
    }

    private func row(title: String, subtitle: String, icon: Image, showsChevron: Bool) -> some View {
        HStack(spacing: 14) {
            icon
                .resizable()
                .scaledToFit()
                .frame(width: 24, height: 24)
                .foregroundStyle(.tint)
                .frame(width: 44, height: 44)
                .background(Theme.accentTint, in: RoundedRectangle(cornerRadius: 12))

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .fontWeight(.semibold)
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundStyle(Theme.secondaryText)
            }

            Spacer(minLength: 0)

            if showsChevron {
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.tertiary)
            }
        }
        .padding(14)
        .background(Theme.card, in: RoundedRectangle(cornerRadius: Theme.Radius.card))
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    NavigationStack {
        VStack(spacing: 12) {
            TrailerCard(trailer: .sample(name: "Pontoon Trailer", type: .trailer, unit: .none, reading: nil), onAddTrailer: {})
            TrailerCard(trailer: nil, onAddTrailer: {})
        }
        .padding()
        .background(Theme.background)
    }
}
