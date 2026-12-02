//
//  OfflineBanner.swift
//  MaintenanceTracker
//
//  Shown at the top of the Garage when Supabase can't be reached and the data
//  on screen is the copy saved on the device (mockup 13b).
//

import SwiftUI

struct OfflineBanner: View {
    let onRetry: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "wifi.slash")
                .foregroundStyle(Theme.orange)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 2) {
                Text("Can't connect")
                    .font(.subheadline.weight(.semibold))
                Text("Pull to retry. Showing data saved on this \(UIDevice.current.model).")
                    .font(.footnote)
                    .foregroundStyle(Theme.secondaryText)
            }

            Spacer(minLength: 8)

            Button("Retry", action: onRetry)
                .font(.subheadline.weight(.semibold))
                .buttonStyle(.bordered)
        }
        .padding(14)
        .background(Theme.orangeBackground, in: RoundedRectangle(cornerRadius: Theme.Radius.card))
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    OfflineBanner(onRetry: {})
        .padding()
}
