//
//  VehicleImageSection.swift
//  MaintenanceTracker
//
//  The top of the Add/Edit Vehicle form: a round preview of the vehicle's picture
//  with buttons to choose a symbol, choose or take a photo, or remove the photo.
//

import PhotosUI
import SwiftUI

struct VehicleImageSection: View {
    let vehicleName: String
    /// The saved vehicle when editing, so its current photo can be shown.
    let existingVehicle: Vehicle?
    @Binding var symbol: VehicleSymbol
    @Binding var color: VehicleColor
    @Binding var photo: PhotoChange

    @State private var pickerItem: PhotosPickerItem?
    @State private var isChoosingSymbol = false
    @State private var isTakingPhoto = false

    private let previewSize: CGFloat = 96

    /// Whether the vehicle will have a photo after saving.
    private var hasPhoto: Bool {
        switch photo {
        case .keep: existingVehicle?.photoPath != nil
        case .replace: true
        case .remove: false
        }
    }

    var body: some View {
        Section {
            VStack(spacing: 14) {
                preview
                buttons
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
        }
        .onChange(of: pickerItem) {
            Task { await loadPickedPhoto() }
        }
        .sheet(isPresented: $isChoosingSymbol) {
            SymbolPickerView(vehicleName: vehicleName, symbol: $symbol, color: $color)
        }
        .fullScreenCover(isPresented: $isTakingPhoto) {
            CameraPicker { image in
                photo = .replace(image)
            }
            .ignoresSafeArea()
        }
    }

    @ViewBuilder
    private var preview: some View {
        Group {
            if case .replace(let image) = photo {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .frame(width: previewSize, height: previewSize)
            } else if hasPhoto, let existingVehicle {
                VehicleThumbnail(vehicle: existingVehicle, size: previewSize, cornerRadius: previewSize / 2)
            } else {
                SymbolTile(symbol: symbol, color: color.color, size: previewSize)
            }
        }
        .clipShape(Circle())
        .accessibilityHidden(true)
    }

    private var buttons: some View {
        VStack(spacing: 10) {
            HStack(spacing: 10) {
                Button("Choose Symbol") {
                    isChoosingSymbol = true
                }

                PhotosPicker(hasPhoto ? "Change Photo" : "Choose Photo", selection: $pickerItem, matching: .images)
            }
            .buttonStyle(.bordered)
            .controlSize(.large)

            HStack(spacing: 16) {
                if CameraPicker.isAvailable {
                    Button {
                        isTakingPhoto = true
                    } label: {
                        TextLinkLabel(text: "Take Photo")
                    }
                }
                if hasPhoto {
                    Button(role: .destructive) {
                        photo = .remove
                        pickerItem = nil
                    } label: {
                        TextLinkLabel(text: "Remove Photo")
                    }
                }
            }
            .font(.subheadline)
        }
        // Keeps each button tappable on its own inside a Form row.
        .buttonStyle(.borderless)
    }

    private func loadPickedPhoto() async {
        guard let pickerItem,
              let data = try? await pickerItem.loadTransferable(type: Data.self),
              let image = UIImage(data: data)
        else {
            return
        }
        photo = .replace(image)
    }
}

/// A text-only button label with a full-size tap area (at least 44 points tall),
/// so small links like "Take Photo" are easy to hit.
private struct TextLinkLabel: View {
    let text: String

    var body: some View {
        Text(text)
            .padding(.horizontal, 8)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
    }
}
