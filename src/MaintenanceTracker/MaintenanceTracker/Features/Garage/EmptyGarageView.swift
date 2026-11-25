//
//  EmptyGarageView.swift
//  MaintenanceTracker
//
//  What a new user sees before adding anything (mockup 2c).
//

import SwiftUI

struct EmptyGarageView: View {
    let onAddVehicle: () -> Void

    var body: some View {
        VStack(spacing: 16) {
            VehicleSymbol.car.image
                .resizable()
                .scaledToFit()
                .frame(width: 64, height: 64)
                .foregroundStyle(.tint)
                .padding(28)
                .background(Theme.accentTint, in: Circle())
                .accessibilityHidden(true)

            Text("Add your first vehicle")
                .font(.title2.bold())

            Text("Cars, trucks, boats, motorcycles — keep every oil change and reminder in one calm place.")
                .foregroundStyle(Theme.secondaryText)
                .multilineTextAlignment(.center)

            Button("Add Vehicle", action: onAddVehicle)
                .buttonStyle(CapsuleButtonStyle())
                .padding(.top, 8)

            Text("It takes about 30 seconds.")
                .font(.footnote)
                .foregroundStyle(Theme.secondaryText)
        }
        .padding(32)
    }
}

#Preview {
    EmptyGarageView(onAddVehicle: {})
}
