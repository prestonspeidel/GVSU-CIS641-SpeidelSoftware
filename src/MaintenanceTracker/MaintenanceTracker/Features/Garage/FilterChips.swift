//
//  FilterChips.swift
//  MaintenanceTracker
//
//  The row of filter buttons across the top of the Garage (All, Cars & Trucks, Boats...).
//

import SwiftUI

struct FilterChips: View {
    @Binding var selection: GarageFilter

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(GarageFilter.allCases) { filter in
                    chip(for: filter)
                }
            }
            .padding(.horizontal, Theme.Spacing.screenEdge)
        }
    }

    private func chip(for filter: GarageFilter) -> some View {
        let isSelected = filter == selection

        return Button {
            selection = filter
        } label: {
            Text(filter.title)
                .font(.subheadline.weight(isSelected ? .semibold : .medium))
                .padding(.horizontal, 15)
                .frame(minHeight: 36)
                .foregroundStyle(isSelected ? Theme.onAccent : .primary)
                .background(isSelected ? Color.accentColor : Theme.card, in: Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

#Preview {
    FilterChips(selection: .constant(.all))
        .padding(.vertical)
        .background(Theme.background)
}
