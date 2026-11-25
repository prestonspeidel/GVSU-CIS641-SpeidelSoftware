//
//  ArchivedRow.swift
//  MaintenanceTracker
//
//  The "Archived (2)" row at the bottom of the Garage. Opens the archived list.
//

import SwiftUI

struct ArchivedRow: View {
    let count: Int

    var body: some View {
        NavigationLink {
            ArchivedListView()
        } label: {
            HStack(spacing: 12) {
                Image(systemName: "archivebox")
                    .foregroundStyle(Theme.secondaryText)
                Text("Archived")
                Spacer()
                Text("\(count)")
                    .foregroundStyle(Theme.secondaryText)
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.tertiary)
            }
            .padding(.horizontal, 18)
            .frame(minHeight: 52)
            .background(Theme.card, in: RoundedRectangle(cornerRadius: Theme.Radius.group))
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    NavigationStack {
        ArchivedRow(count: 2)
            .padding()
            .background(Theme.background)
    }
    .environment(GarageStore.preview)
}
