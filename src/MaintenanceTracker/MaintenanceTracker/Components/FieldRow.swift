//
//  FieldRow.swift
//  MaintenanceTracker
//
//  One row in a FieldGroup: a label on the left and a field on the right.
//

import SwiftUI

struct FieldRow<Field: View>: View {
    let label: String
    @ViewBuilder let field: Field

    // Grows with the user's text size so the labels never get cut off.
    @ScaledMetric private var labelWidth = 82

    var body: some View {
        HStack(spacing: 12) {
            Text(label)
                .frame(width: labelWidth, alignment: .leading)
            field
        }
        .padding(.horizontal, 18)
        .frame(minHeight: 52)
    }
}

#Preview {
    FieldRow(label: "Email") {
        TextField("Email", text: .constant(""), prompt: Text(verbatim: "you@example.com"))
    }
}
