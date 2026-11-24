//
//  TitleChips.swift
//  MaintenanceTracker
//
//  Quick-pick buttons under the Title field, made from the user's own past titles.
//  Tapping one fills in the title.
//

import SwiftUI

struct TitleChips: View {
    let titles: [String]
    @Binding var selection: String

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(titles, id: \.self) { title in
                    chip(for: title)
                }
            }
        }
        .accessibilityLabel("Recent titles")
    }

    private func chip(for title: String) -> some View {
        let isSelected = selection.caseInsensitiveCompare(title) == .orderedSame

        return Button {
            selection = title
        } label: {
            Text(title)
                .font(.subheadline.weight(.medium))
                .padding(.horizontal, 12)
                .frame(minHeight: 34)
                .foregroundStyle(isSelected ? Theme.onAccent : Color.accentColor)
                .background(isSelected ? Color.accentColor : Theme.accentTint, in: Capsule())
        }
        .buttonStyle(.borderless)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

#Preview {
    TitleChips(titles: ["Oil Change", "Tire Rotation", "Air Filter"], selection: .constant("Oil Change"))
        .padding()
}
