//
//  LoadingGarageList.swift
//  MaintenanceTracker
//
//  Grey placeholder cards shown while the Garage loads for the first time (mockup 13a).
//

import SwiftUI

struct LoadingGarageList: View {
    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.betweenCards) {
                ForEach(0..<4, id: \.self) { _ in
                    VehicleCard(vehicle: .sample())
                }
            }
            .padding(Theme.Spacing.screenEdge)
            .redacted(reason: .placeholder)
        }
        .disabled(true)
        .accessibilityLabel("Loading vehicles")
    }
}

#Preview {
    LoadingGarageList()
        .background(Theme.background)
        .environment(GarageStore.preview)
}
