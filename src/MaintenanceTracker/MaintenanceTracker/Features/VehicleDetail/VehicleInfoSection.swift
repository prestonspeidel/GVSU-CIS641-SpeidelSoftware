//
//  VehicleInfoSection.swift
//  MaintenanceTracker
//
//  The Info tab of the vehicle detail screen (mockup 5c). Empty fields are left out.
//  Long-press the VIN or hull ID to copy it.
//

import SwiftUI

struct VehicleInfoSection: View {
    let vehicle: Vehicle
    let trailer: Vehicle?
    let records: [MaintenanceRecord]

    private var rows: [(label: String, value: String)] {
        var rows: [(String, String?)] = [
            ("Type", vehicle.type.displayName),
            ("Name", vehicle.name),
        ]
        if vehicle.usageUnit != .none {
            rows.append((vehicle.usageUnit.readingLabel, ReadingFormatter.text(for: vehicle.currentReading, unit: vehicle.usageUnit)))
        }
        rows += [
            ("Year", vehicle.year.map(String.init)),
            ("Make", vehicle.make),
            ("Model", vehicle.model),
            (vehicle.type == .boat ? "Hull ID" : "VIN", vehicle.identifier),
            ("Trailer", trailer?.name),
            ("Added", vehicle.createdAt.formatted(date: .abbreviated, time: .omitted)),
            ("Services logged", records.isEmpty ? nil : "\(records.count)"),
            ("Total spent", records.isEmpty ? nil : MoneyFormatter.text(for: records.compactMap(\.cost).reduce(0, +))),
        ]
        return rows.compactMap { label, value in
            guard let value, !value.isEmpty else {
                return nil
            }
            return (label, value)
        }
    }

    var body: some View {
        VStack(spacing: 16) {
            FieldGroup {
                ForEach(Array(rows.enumerated()), id: \.offset) { index, row in
                    if index > 0 {
                        RowDivider()
                    }
                    LabeledContent(row.label, value: row.value)
                        .padding(.horizontal, 18)
                        .frame(minHeight: 48)
                        .contextMenu {
                            Button("Copy", systemImage: "doc.on.doc") {
                                UIPasteboard.general.string = row.value
                            }
                        }
                }
            }

            if let notes = vehicle.notes {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Notes")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Theme.secondaryText)
                    Text(notes)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(18)
                        .background(Theme.card, in: RoundedRectangle(cornerRadius: Theme.Radius.group))
                        .textSelection(.enabled)
                }
            }
        }
    }
}

#Preview {
    ScrollView {
        VehicleInfoSection(vehicle: .sample(), trailer: nil, records: [.sample()])
            .padding()
    }
    .background(Theme.background)
}
