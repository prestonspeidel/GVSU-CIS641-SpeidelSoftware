//
//  SettingsView.swift
//  MaintenanceTracker
//
//  Settings tab (mockup 11). For now it has the account section;
//  notifications, data export and delete account come later.
//

import SwiftUI

struct SettingsView: View {
    @Environment(SessionStore.self) private var session

    @State private var isShowingChangePassword = false
    @State private var isConfirmingSignOut = false

    var body: some View {
        NavigationStack {
            List {
                Section {
                    LabeledContent("Signed in as", value: session.email)
                    Button("Change Password") {
                        isShowingChangePassword = true
                    }
                } header: {
                    SectionTitle("Account")
                }

                Section {
                    Button("Sign Out", role: .destructive) {
                        isConfirmingSignOut = true
                    }
                }
            }
            .navigationTitle("Settings")
            .sheet(isPresented: $isShowingChangePassword) {
                ChangePasswordView()
            }
            .confirmationDialog("Sign out of Logbook?", isPresented: $isConfirmingSignOut, titleVisibility: .visible) {
                Button("Sign Out", role: .destructive) {
                    Task { await session.signOut() }
                }
            }
        }
    }
}

#Preview {
    SettingsView()
        .environment(SessionStore(state: .signedIn(userID: UUID(), email: "preston@example.com")))
}
