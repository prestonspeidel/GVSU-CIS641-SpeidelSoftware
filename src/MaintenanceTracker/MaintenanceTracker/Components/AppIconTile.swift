//
//  AppIconTile.swift
//  MaintenanceTracker
//
//  The teal app tile shown at the top of the Sign In screen.
//

import SwiftUI

struct AppIconTile: View {
    var body: some View {
        Image(systemName: "car.side.fill")
            .font(.system(size: 46, weight: .medium))
            .foregroundStyle(.white)
            .frame(width: 104, height: 104)
            .background(Theme.brand, in: RoundedRectangle(cornerRadius: 24))
            .shadow(color: Theme.brand.opacity(0.35), radius: 15, y: 10)
            .accessibilityHidden(true)
    }
}

#Preview {
    AppIconTile()
}
