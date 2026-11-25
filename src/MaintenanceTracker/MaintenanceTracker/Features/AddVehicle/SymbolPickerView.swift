//
//  SymbolPickerView.swift
//  MaintenanceTracker
//
//  Choose a vehicle's symbol and background color (mockup 4).
//  Changes only apply when the user taps Done.
//

import SwiftUI

struct SymbolPickerView: View {
    let vehicleName: String
    @Binding var symbol: VehicleSymbol
    @Binding var color: VehicleColor

    @Environment(\.dismiss) private var dismiss
    @State private var pickedSymbol: VehicleSymbol
    @State private var pickedColor: VehicleColor

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 10), count: 4)

    init(vehicleName: String, symbol: Binding<VehicleSymbol>, color: Binding<VehicleColor>) {
        self.vehicleName = vehicleName
        _symbol = symbol
        _color = color
        _pickedSymbol = State(initialValue: symbol.wrappedValue)
        _pickedColor = State(initialValue: color.wrappedValue)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 28) {
                    preview
                    colorRow
                    symbolGrid

                    Text("Symbols adapt to dark mode and larger text sizes.")
                        .font(.footnote)
                        .foregroundStyle(Theme.secondaryText)
                }
                .padding(Theme.Spacing.screenEdge)
            }
            .background(Theme.background)
            .navigationTitle("Choose Symbol")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        symbol = pickedSymbol
                        color = pickedColor
                        dismiss()
                    }
                }
            }
        }
    }

    private var preview: some View {
        VStack(spacing: 10) {
            SymbolTile(symbol: pickedSymbol, color: pickedColor.color, size: 120)
                .clipShape(Circle())
                .shadow(color: .black.opacity(0.18), radius: 14, y: 10)
            Text(vehicleName.isEmpty ? "New Vehicle" : vehicleName)
                .font(.headline)
            Text(pickedSymbol.displayName)
                .font(.subheadline)
                .foregroundStyle(Theme.secondaryText)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Preview: \(pickedSymbol.displayName), \(pickedColor.name)")
    }

    private var colorRow: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Color")
                .font(.headline)
            HStack(spacing: 0) {
                ForEach(VehicleColor.all) { option in
                    Button {
                        pickedColor = option
                    } label: {
                        Circle()
                            .fill(option.color)
                            .frame(width: 34, height: 34)
                            .overlay {
                                if option == pickedColor {
                                    Circle()
                                        .stroke(option.color, lineWidth: 2.5)
                                        .padding(-5)
                                }
                            }
                            .frame(maxWidth: .infinity, minHeight: 44)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(option.name)
                    .accessibilityAddTraits(option == pickedColor ? .isSelected : [])
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var symbolGrid: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Symbol")
                .font(.headline)
            LazyVGrid(columns: columns, spacing: 10) {
                ForEach(VehicleSymbol.allCases) { option in
                    symbolButton(for: option)
                }
            }
        }
    }

    private func symbolButton(for option: VehicleSymbol) -> some View {
        let isSelected = option == pickedSymbol

        return Button {
            pickedSymbol = option
        } label: {
            option.image
                .resizable()
                .scaledToFit()
                .frame(width: 32, height: 32)
                .frame(maxWidth: .infinity, minHeight: 72)
                .foregroundStyle(isSelected ? Color.accentColor : .primary)
                .background(isSelected ? Theme.accentTint : Theme.card, in: RoundedRectangle(cornerRadius: Theme.Radius.thumbnail))
                .overlay {
                    if isSelected {
                        RoundedRectangle(cornerRadius: Theme.Radius.thumbnail)
                            .stroke(Color.accentColor, lineWidth: 2)
                    }
                }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(option.displayName)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

#Preview {
    SymbolPickerView(vehicleName: "Daily Driver", symbol: .constant(.suv), color: .constant(VehicleColor.all[2]))
}
