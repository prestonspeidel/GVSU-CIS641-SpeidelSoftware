//
//  ChangePasswordView.swift
//  MaintenanceTracker
//
//  Lets a signed-in user pick a new password. No email step is needed.
//

import SwiftUI

struct ChangePasswordView: View {
    @Environment(\.dismiss) private var dismiss

    @State private var password = ""
    @State private var confirmation = ""
    @State private var errorMessage: String?
    @State private var isSaving = false

    private var rules: PasswordRules {
        PasswordRules(password: password, confirmation: confirmation)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    FieldGroup {
                        FieldRow(label: "New") {
                            PasswordField(placeholder: "New password", text: $password, contentType: .newPassword, accessibilityName: "New password")
                        }
                        RowDivider()
                        FieldRow(label: "Confirm") {
                            PasswordField(placeholder: "Re-enter password", text: $confirmation, contentType: .newPassword, accessibilityName: "Confirm password")
                        }
                    }

                    if rules.showsMismatch {
                        ErrorMessage(text: "Passwords don't match. Re-enter your password.")
                    }

                    PasswordChecklist(rules: rules)
                        .padding(.horizontal, 6)

                    if let errorMessage {
                        ErrorMessage(text: errorMessage)
                    }
                }
                .padding(20)
            }
            .background(Theme.background)
            .navigationTitle("Change Password")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    if isSaving {
                        ProgressView()
                    } else {
                        Button("Save") {
                            Task { await save() }
                        }
                        .disabled(!rules.allMet)
                    }
                }
            }
            .interactiveDismissDisabled(!password.isEmpty || isSaving)
        }
    }

    private func save() async {
        isSaving = true
        errorMessage = nil

        do {
            try await AuthService().updatePassword(to: password)
            dismiss()
        } catch {
            errorMessage = AuthService.message(for: error)
        }

        isSaving = false
    }
}

#Preview {
    ChangePasswordView()
}
