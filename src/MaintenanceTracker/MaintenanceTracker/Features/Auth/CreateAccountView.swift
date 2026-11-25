//
//  CreateAccountView.swift
//  MaintenanceTracker
//
//  Create Account screen (mockup 1b). On success the user is signed in right away.
//

import SwiftUI

struct CreateAccountView: View {
    @Environment(\.dismiss) private var dismiss

    @State private var email: String
    @State private var password = ""
    @State private var confirmation = ""
    @State private var errorMessage: String?
    @State private var accountAlreadyExists = false
    @State private var isCreating = false
    @FocusState private var focusedField: Field?

    private enum Field {
        case email, password, confirmation
    }

    /// Starts with whatever the user already typed on the Sign In screen.
    init(email: String = "") {
        _email = State(initialValue: email)
    }

    private var rules: PasswordRules {
        PasswordRules(password: password, confirmation: confirmation)
    }

    private var canCreate: Bool {
        EmailRules.looksValid(email) && rules.allMet && !isCreating
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                Text("Keep your garage backed up and in sync.")
                    .foregroundStyle(Theme.secondaryText)
                    .frame(maxWidth: .infinity, alignment: .leading)

                fields

                if rules.showsMismatch {
                    ErrorMessage(text: "Passwords don't match. Re-enter your password.")
                }

                PasswordChecklist(rules: rules)
                    .padding(.horizontal, 6)

                if let errorMessage {
                    ErrorMessage(text: errorMessage)
                }

                if accountAlreadyExists {
                    Button("Sign In Instead") {
                        dismiss()
                    }
                    .buttonStyle(CapsuleButtonStyle(isPrimary: false))
                }

                createButton

                HStack(spacing: 4) {
                    Text("Already have an account?")
                        .foregroundStyle(Theme.secondaryText)
                    Button("Sign In") {
                        dismiss()
                    }
                    .fontWeight(.semibold)
                }
                .font(.subheadline)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
        }
        .scrollDismissesKeyboard(.interactively)
        .background(Theme.background)
        .navigationTitle("Create Account")
        .navigationBarTitleDisplayMode(.large)
        .disabled(isCreating)
    }

    private var fields: some View {
        FieldGroup {
            FieldRow(label: "Email") {
                TextField("Email", text: $email, prompt: Text(verbatim: "you@example.com"))
                    .accessibilityLabel("Email")
                    .textContentType(.username)
                    .keyboardType(.emailAddress)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .submitLabel(.next)
                    .focused($focusedField, equals: .email)
                    .onSubmit { focusedField = .password }
            }
            RowDivider()
            FieldRow(label: "Password") {
                PasswordField(placeholder: "Required", text: $password, contentType: .newPassword)
                    .submitLabel(.next)
                    .focused($focusedField, equals: .password)
                    .onSubmit { focusedField = .confirmation }
            }
            RowDivider()
            FieldRow(label: "Confirm") {
                PasswordField(placeholder: "Required", text: $confirmation, contentType: .newPassword, accessibilityName: "Confirm password")
                    .submitLabel(.done)
                    .focused($focusedField, equals: .confirmation)
                    .onSubmit { Task { await createAccount() } }
            }
        }
        .onChange(of: email) {
            errorMessage = nil
            accountAlreadyExists = false
        }
    }

    private var createButton: some View {
        Button {
            Task { await createAccount() }
        } label: {
            HStack(spacing: 8) {
                if isCreating {
                    ProgressView()
                        .tint(Theme.onAccent)
                }
                Text(isCreating ? "Creating Account…" : "Create Account")
            }
        }
        .buttonStyle(CapsuleButtonStyle())
        .disabled(!canCreate)
    }

    private func createAccount() async {
        guard canCreate else {
            return
        }
        focusedField = nil
        isCreating = true
        errorMessage = nil
        accountAlreadyExists = false

        do {
            try await AuthService().signUp(email: email, password: password)
            // The user is now signed in, and RootView switches to the main tabs.
        } catch {
            errorMessage = AuthService.message(for: error)
            accountAlreadyExists = AuthService.isAccountAlreadyExists(error)
        }

        isCreating = false
    }
}

#Preview {
    NavigationStack {
        CreateAccountView(email: "preston@example.com")
    }
}
