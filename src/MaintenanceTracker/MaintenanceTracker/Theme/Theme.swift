//
//  Theme.swift
//  MaintenanceTracker
//
//  Colors and sizes from the Logbook mockups, kept in one place so screens stay consistent.
//  Custom colors are in Assets.xcassets with light and dark versions.
//

import SwiftUI

enum Theme {
    // MARK: - Surfaces
    // The mockup's background and card colors match these system colors exactly,
    // and system colors also adjust for accessibility settings like Increase Contrast.

    static let background = Color(.systemGroupedBackground)
    static let card = Color(.secondarySystemGroupedBackground)
    static let fieldBackground = Color(.tertiarySystemFill)

    /// Gray text for details and captions. Slightly darker than the system's secondary color
    /// so it passes the 4.5:1 contrast check on the gray background (found by the accessibility audit).
    static let secondaryText = Color(.secondaryText)

    // MARK: - Accent
    // The accent color itself is AccentColor in the asset catalog, used through .tint.

    static let accentTint = Color(.accentTint)

    /// Text and icons on top of the accent color (white in light mode, dark teal in dark mode).
    static let onAccent = Color(.onAccent)

    /// The Logbook teal used for the app tile. It stays the same in light and dark mode.
    static let brand = Color(red: 10 / 255, green: 92 / 255, blue: 115 / 255)

    // MARK: - Status colors (text color on a matching light background)

    static let green = Color(.statusGreen)
    static let greenBackground = Color(.statusGreenBackground)
    static let amber = Color(.statusAmber)
    static let amberBackground = Color(.statusAmberBackground)
    static let orange = Color(.statusOrange)
    static let orangeBackground = Color(.statusOrangeBackground)
    static let red = Color(.statusRed)
    static let redBackground = Color(.statusRedBackground)
    static let gray = Color(.statusGray)
    static let grayBackground = Color(.statusGrayBackground)

    // MARK: - Sizes

    enum Radius {
        static let card: CGFloat = 24
        static let group: CGFloat = 26
        static let thumbnail: CGFloat = 18
    }

    enum Spacing {
        static let screenEdge: CGFloat = 16
        static let betweenCards: CGFloat = 10
    }

    static let primaryButtonHeight: CGFloat = 54
    static let thumbnailSize: CGFloat = 66
}

#Preview("Status colors") {
    let samples: [(String, Color, Color)] = [
        ("All caught up", Theme.green, Theme.greenBackground),
        ("Winterize by Nov 1", Theme.amber, Theme.amberBackground),
        ("Oil change due in 286 mi", Theme.orange, Theme.orangeBackground),
        ("2 overdue", Theme.red, Theme.redBackground),
        ("Completed", Theme.gray, Theme.grayBackground),
    ]

    VStack(alignment: .leading, spacing: 12) {
        ForEach(samples, id: \.0) { label, textColor, backgroundColor in
            Text(label)
                .font(.footnote.weight(.semibold))
                .foregroundStyle(textColor)
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .background(backgroundColor, in: Capsule())
        }
        Text("Accent tint")
            .padding()
            .background(Theme.accentTint, in: RoundedRectangle(cornerRadius: Theme.Radius.card))
            .foregroundStyle(.tint)
    }
    .padding()
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(Theme.background)
}
