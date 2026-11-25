//
//  PasswordField.swift
//  MaintenanceTracker
//
//  A password field with an eye button to show or hide what was typed.
//

import SwiftUI

struct PasswordField: View {
    let placeholder: String
    @Binding var text: String

    /// .password for signing in, .newPassword for creating one (lets iOS suggest a strong password).
    var contentType: UITextContentType = .password

    /// What VoiceOver calls this field, e.g. "Password" or "Confirm password".
    var accessibilityName = "Password"

    @State private var isShowingPassword = false

    var body: some View {
        HStack {
            Group {
                if isShowingPassword {
                    TextField(placeholder, text: $text)
                } else {
                    SecureField(placeholder, text: $text)
                }
            }
            .textContentType(contentType)
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled()
            .accessibilityLabel(accessibilityName)

            Button {
                isShowingPassword.toggle()
            } label: {
                Image(systemName: isShowingPassword ? "eye.slash" : "eye")
                    .foregroundStyle(Theme.secondaryText)
                    .frame(minWidth: 44, minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(isShowingPassword ? "Hide password" : "Show password")
        }
    }
}

#Preview {
    PasswordField(placeholder: "Password", text: .constant("hunter22"))
        .padding()
}
