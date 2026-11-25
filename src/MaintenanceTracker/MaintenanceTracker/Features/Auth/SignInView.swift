//
//  SignInView.swift
//  MaintenanceTracker
//
//  Sign In screen (mockup 1).
//

import SwiftUI

struct SignInView: View {
    @Environment(SessionStore.self) private var session

    @State private var email = ""
    @State private var password = ""
    @State private var errorMessage: String?
    @State private var isSigningIn = false
    @FocusState private var focusedField: Field?

    private enum Field {
        case email, password
    }

    private var canSignIn: Bool {
        !email.isEmpty && !password.isEmpty && !isSigningIn
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 36) {
                header

                VStack(spacing: 14) {
                    fields

                    if let message = errorMessage ?? session.signedOutMessage {
                        ErrorMessage(text: message)
                    }

                    signInButton

                    NavigationLink("Create Account") {
                        CreateAccountView(email: email)
                    }
                    .buttonStyle(CapsuleButtonStyle(isPrimary: false))
                }

                Text("Your garage syncs across your iPhone and iPad.")
                    .font(.footnote)
                    .foregroundStyle(Theme.secondaryText)
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, 20)
            .padding(.top, 60)
            .padding(.bottom, 24)
        }
        .scrollDismissesKeyboard(.interactively)
        .background(Theme.background)
        .disabled(isSigningIn)
    }

    private var header: some View {
        VStack(spacing: 14) {
            AppIconTile()
            Text("Logbook")
                .font(.largeTitle.bold())
                .padding(.top, 6)
            Text("Every service, for everything you own.")
                .foregroundStyle(Theme.secondaryText)
                .multilineTextAlignment(.center)
        }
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
                PasswordField(placeholder: "Required", text: $password)
                    .submitLabel(.go)
                    .focused($focusedField, equals: .password)
                    .onSubmit { Task { await signIn() } }
            }
        }
        .onChange(of: email) { clearMessages() }
        .onChange(of: password) { clearMessages() }
    }

    private var signInButton: some View {
        Button {
            Task { await signIn() }
        } label: {
            HStack(spacing: 8) {
                if isSigningIn {
                    ProgressView()
                        .tint(Theme.onAccent)
                }
                Text(isSigningIn ? "Signing In…" : "Sign In")
            }
        }
        .buttonStyle(CapsuleButtonStyle())
        .disabled(!canSignIn)
        .padding(.top, 8)
    }

    private func signIn() async {
        guard canSignIn else {
            return
        }
        focusedField = nil
        isSigningIn = true

        do {
            try await AuthService().signIn(email: email, password: password)
            // SessionStore hears about the new session and RootView switches to the main tabs.
        } catch {
            errorMessage = AuthService.message(for: error)
        }

        isSigningIn = false
    }

    private func clearMessages() {
        errorMessage = nil
        session.signedOutMessage = nil
    }
}

#Preview {
    NavigationStack {
        SignInView()
    }
    .environment(SessionStore(state: .signedOut))
}
