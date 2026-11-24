//
//  ErrorMessage.swift
//  MaintenanceTracker
//
//  A short red message shown under a form when something goes wrong.
//

import SwiftUI

struct ErrorMessage: View {
    let text: String

    var body: some View {
        Label(text, systemImage: "exclamationmark.circle.fill")
            .font(.footnote)
            .foregroundStyle(Theme.red)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 6)
    }
}

#Preview {
    ErrorMessage(text: "Email or password is incorrect.")
        .padding()
}
