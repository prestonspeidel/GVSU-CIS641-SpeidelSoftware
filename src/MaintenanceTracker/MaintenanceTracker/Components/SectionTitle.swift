//
//  SectionTitle.swift
//  MaintenanceTracker
//
//  The small heading above a group of form fields ("Required", "Notes").
//  Uses Theme.secondaryText because the system's default heading gray is slightly
//  under the 4.5:1 contrast minimum (found by the accessibility audit).
//

import SwiftUI

struct SectionTitle: View {
    let text: String

    init(_ text: String) {
        self.text = text
    }

    var body: some View {
        Text(text)
            .foregroundStyle(Theme.secondaryText)
    }
}

#Preview {
    Form {
        Section {
            Text("Daily Driver")
        } header: {
            SectionTitle("Required")
        }
    }
}
