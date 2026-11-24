//
//  FieldGroup.swift
//  MaintenanceTracker
//
//  A rounded card that holds form rows, like the grouped fields in the mockups.
//  Put a RowDivider between rows.
//

import SwiftUI

struct FieldGroup<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        VStack(spacing: 0) {
            content
        }
        .background(Theme.card, in: RoundedRectangle(cornerRadius: Theme.Radius.group))
    }
}

/// The thin line between rows in a FieldGroup, inset to line up with the text.
struct RowDivider: View {
    var body: some View {
        Divider()
            .padding(.leading, 18)
    }
}

#Preview {
    FieldGroup {
        FieldRow(label: "Email") {
            TextField("Email", text: .constant(""), prompt: Text(verbatim: "you@example.com"))
        }
        RowDivider()
        FieldRow(label: "Password") {
            PasswordField(placeholder: "Required", text: .constant("secret"))
        }
    }
    .padding()
    .background(Theme.background)
}
