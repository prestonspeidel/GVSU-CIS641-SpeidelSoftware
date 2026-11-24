//
//  VehicleThumbnail.swift
//  MaintenanceTracker
//
//  A vehicle's picture: its uploaded photo, or its symbol on its color.
//  The symbol also shows while the photo is loading or if it can't load.
//

import SwiftUI

struct VehicleThumbnail: View {
    let vehicle: Vehicle
    var size: CGFloat = Theme.thumbnailSize
    var cornerRadius: CGFloat = Theme.Radius.thumbnail

    @Environment(GarageStore.self) private var garage
    @State private var photoURL: URL?

    var body: some View {
        ZStack {
            SymbolTile(symbol: vehicle.symbol, color: vehicle.symbolColor.color, size: size)

            if let photoURL {
                AsyncImage(url: photoURL) { image in
                    image
                        .resizable()
                        .scaledToFill()
                } placeholder: {
                    Color.clear
                }
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
        .accessibilityHidden(true)
        .task(id: vehicle.photoPath) {
            photoURL = await garage.photoURL(for: vehicle)
        }
    }
}

/// A vehicle symbol drawn in white on a colored square. Also used by the symbol picker.
struct SymbolTile: View {
    let symbol: VehicleSymbol
    let color: Color
    let size: CGFloat

    var body: some View {
        symbol.image
            .resizable()
            .scaledToFit()
            .foregroundStyle(.white)
            .padding(size * 0.2)
            .frame(width: size, height: size)
            .background(color)
    }
}

#Preview {
    HStack {
        VehicleThumbnail(vehicle: .sample())
        VehicleThumbnail(vehicle: .sample(type: .boat, symbol: .boat, colorHex: "#0A5C73"), size: 96, cornerRadius: 48)
    }
    .environment(GarageStore.preview)
}
