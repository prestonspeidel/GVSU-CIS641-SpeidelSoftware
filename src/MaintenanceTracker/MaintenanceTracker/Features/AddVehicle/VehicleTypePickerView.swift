//
//  VehicleTypePickerView.swift
//  MaintenanceTracker
//
//  Step 1 of Add Vehicle: choose what kind of vehicle it is (mockup 3a).
//  Choosing a type opens the form in step 2.
//

import SwiftUI

struct VehicleTypePickerView: View {
    /// Called after the vehicle is saved, so the Garage can close the sheet and show a toast.
    let onSaved: (Toast) -> Void

    @Environment(\.dismiss) private var dismiss

    private let columns = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Step 1 of 2")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.tint)
                    Text("What are you adding?")
                        .font(.title2.bold())
                    Text("Pick the closest match.")
                        .foregroundStyle(Theme.secondaryText)
                }

                LazyVGrid(columns: columns, spacing: 12) {
                    ForEach(VehicleType.addable, id: \.self) { type in
                        NavigationLink {
                            VehicleFormView(mode: .add(type), onSaved: onSaved)
                        } label: {
                            TypeTile(type: type)
                        }
                        .buttonStyle(.plain)
                    }
                }

                Text("Other covers tractors, ATVs, RVs, jet skis and anything else with an engine.")
                    .font(.footnote)
                    .foregroundStyle(Theme.secondaryText)
            }
            .padding(Theme.Spacing.screenEdge)
        }
        .background(Theme.background)
        .navigationTitle("Add Vehicle")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel") {
                    dismiss()
                }
            }
        }
    }
}

/// One large button in the type grid, with the type's symbol and name.
private struct TypeTile: View {
    let type: VehicleType

    var body: some View {
        VStack(spacing: 10) {
            type.defaultSymbol.image
                .resizable()
                .scaledToFit()
                .frame(width: 44, height: 44)
                .foregroundStyle(.tint)
            Text(type.displayName)
                .fontWeight(.semibold)
        }
        .frame(maxWidth: .infinity, minHeight: 120)
        .background(Theme.card, in: RoundedRectangle(cornerRadius: Theme.Radius.card))
    }
}

#Preview {
    NavigationStack {
        VehicleTypePickerView(onSaved: { _ in })
    }
    .environment(GarageStore.preview)
}
