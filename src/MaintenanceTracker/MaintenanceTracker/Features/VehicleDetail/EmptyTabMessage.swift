//
//  EmptyTabMessage.swift
//  MaintenanceTracker
//
//  The message shown when a vehicle's Upcoming or History tab has nothing in it yet.
//

import SwiftUI

struct EmptyTabMessage: View {
    let systemImage: String
    let title: String
    let message: String

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: systemImage)
                .font(.largeTitle)
                .foregroundStyle(.tertiary)
            Text(title)
                .font(.headline)
            Text(message)
                .font(.subheadline)
                .foregroundStyle(Theme.secondaryText)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 32)
        .padding(.horizontal, 20)
        .background(Theme.card, in: RoundedRectangle(cornerRadius: Theme.Radius.card))
    }
}

#Preview {
    EmptyTabMessage(systemImage: "wrench.and.screwdriver", title: "No service logged yet", message: "Past maintenance will show up here.")
        .padding()
        .background(Theme.background)
}
