//
//  DetailHeader.swift
//  MaintenanceTracker
//
//  The top of the vehicle detail screen: picture, name, and year/make/model.
//

import SwiftUI

struct DetailHeader: View {
    let vehicle: Vehicle

    var body: some View {
        HStack(spacing: 16) {
            VehicleThumbnail(vehicle: vehicle, size: 76, cornerRadius: 22)

            VStack(alignment: .leading, spacing: 2) {
                Text(vehicle.name)
                    .font(.title2.bold())
                if !vehicle.yearMakeModel.isEmpty {
                    Text(vehicle.yearMakeModel)
                        .foregroundStyle(Theme.secondaryText)
                }
                if vehicle.isArchived {
                    Text("Archived")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Theme.gray)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(Theme.grayBackground, in: Capsule())
                        .padding(.top, 4)
                }
            }
            Spacer(minLength: 0)
        }
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    DetailHeader(vehicle: .sample())
        .padding()
        .environment(GarageStore.preview)
}
