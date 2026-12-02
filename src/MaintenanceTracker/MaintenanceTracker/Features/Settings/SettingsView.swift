//
//  SettingsView.swift
//  MaintenanceTracker
//
//  Settings tab (mockup 11): account, notification preferences, data export,
//  sign out and delete account.
//

import SwiftUI
import UserNotifications

struct SettingsView: View {
    @Environment(SessionStore.self) private var session
    @Environment(GarageStore.self) private var garage
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.openURL) private var openURL

    @AppStorage(NotificationSettings.enabledKey) private var notificationsEnabled = true
    @AppStorage(NotificationSettings.daysBeforeKey) private var daysBefore = NotificationSettings.defaultDaysBefore

    @State private var permission: UNAuthorizationStatus = .notDetermined
    @State private var isShowingChangePassword = false
    @State private var isConfirmingSignOut = false
    @State private var isConfirmingDelete = false
    @State private var deleteConfirmation = ""
    @State private var isDeleting = false
    @State private var errorMessage: String?
    @State private var sharedFiles: SharedFiles?

    private let scheduler = NotificationScheduler()

    var body: some View {
        NavigationStack {
            List {
                accountHeader
                notificationsSection
                dataSection
                accountSection
                deleteSection
            }
            .navigationTitle("Settings")
            .disabled(isDeleting)
            .overlay {
                if isDeleting {
                    ProgressView("Deleting account…")
                        .padding(24)
                        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
                }
            }
            .sheet(isPresented: $isShowingChangePassword) {
                ChangePasswordView()
            }
            .sheet(item: $sharedFiles) { files in
                ShareSheet(files: files)
            }
            .confirmationDialog("Sign out of Logbook?", isPresented: $isConfirmingSignOut, titleVisibility: .visible) {
                Button("Sign Out", role: .destructive) {
                    Task { await session.signOut() }
                }
            }
            .alert("Delete Account?", isPresented: $isConfirmingDelete) {
                TextField("DELETE", text: $deleteConfirmation)
                    .textInputAutocapitalization(.characters)
                    .autocorrectionDisabled()
                Button("Delete Account", role: .destructive) {
                    Task { await deleteAccount() }
                }
                .disabled(deleteConfirmation != "DELETE")
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This permanently deletes your account, all vehicles, service history and reminders. It can't be undone. Type DELETE to confirm.")
            }
            .task {
                await refreshPermission()
            }
            .onChange(of: scenePhase) {
                // The user may have changed notification permission in the Settings app.
                if scenePhase == .active {
                    Task { await refreshPermission() }
                }
            }
            .onChange(of: notificationsEnabled) {
                Task { await notificationsToggled() }
            }
            .onChange(of: daysBefore) {
                Task { await garage.syncNotifications() }
            }
        }
    }

    // MARK: - Sections

    private var accountHeader: some View {
        Section {
            HStack(spacing: 14) {
                Text(initials)
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(Theme.onAccent)
                    .frame(width: 56, height: 56)
                    .background(Theme.brand, in: Circle())
                    .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: 2) {
                    Text("Signed in as")
                        .font(.footnote)
                        .foregroundStyle(Theme.secondaryText)
                    Text(session.email)
                        .font(.headline)
                }
            }
            .padding(.vertical, 4)
            .accessibilityElement(children: .combine)
        }
    }

    private var notificationsSection: some View {
        Section {
            if notificationsEnabled && permission == .denied {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Notifications are off for Logbook")
                    Text("Turn them on in the Settings app to get maintenance reminders.")
                        .font(.footnote)
                        .foregroundStyle(Theme.secondaryText)
                    Button("Open Settings") {
                        if let url = URL(string: UIApplication.openNotificationSettingsURLString) {
                            openURL(url)
                        }
                    }
                }
                .padding(.vertical, 4)
            } else {
                Toggle("Reminder Notifications", isOn: $notificationsEnabled)
            }

            if notificationsEnabled {
                Picker("Remind Me", selection: $daysBefore) {
                    ForEach(NotificationPlanner.daysBeforeChoices, id: \.self) { days in
                        Text(days == 1 ? "1 day before" : "\(days) days before").tag(days)
                    }
                }
            }
        } header: {
            SectionTitle("Notifications")
        } footer: {
            Text("Mileage reminders notify you when you update a reading that's within 500 mi or 10 hrs.")
                .foregroundStyle(Theme.secondaryText)
        }
    }

    private var dataSection: some View {
        Section {
            Button("Export All Data", systemImage: "square.and.arrow.up") {
                exportAllData()
            }
        } header: {
            SectionTitle("Data")
        } footer: {
            Text("Saves your vehicles, service history and reminders as spreadsheet (CSV) files.")
                .foregroundStyle(Theme.secondaryText)
        }
    }

    private var accountSection: some View {
        Section {
            Button("Change Password") {
                isShowingChangePassword = true
            }
            Button("Sign Out") {
                isConfirmingSignOut = true
            }
        } header: {
            SectionTitle("Account")
        }
    }

    private var deleteSection: some View {
        Section {
            Button("Delete Account", role: .destructive) {
                deleteConfirmation = ""
                isConfirmingDelete = true
            }
            if let errorMessage {
                ErrorMessage(text: errorMessage)
            }
        } footer: {
            VStack(spacing: 20) {
                Text("Permanently deletes your account, all vehicles, service history and reminders.")
                    .frame(maxWidth: .infinity, alignment: .leading)
                Text(versionText)
                    .frame(maxWidth: .infinity)
            }
            .foregroundStyle(Theme.secondaryText)
        }
    }

    // MARK: - Helpers

    /// "P" for preston@example.com.
    private var initials: String {
        session.email.first.map { String($0).uppercased() } ?? "?"
    }

    /// "Logbook 1.0 (1)"
    private var versionText: String {
        let info = Bundle.main.infoDictionary
        let version = info?["CFBundleShortVersionString"] as? String ?? "1.0"
        let build = info?["CFBundleVersion"] as? String ?? "1"
        return "Logbook \(version) (\(build))"
    }

    private func refreshPermission() async {
        permission = await scheduler.permissionStatus()
    }

    private func notificationsToggled() async {
        if notificationsEnabled {
            await scheduler.requestPermissionIfNeeded()
            await refreshPermission()
        }
        // Turning off clears everything; turning on schedules from the current data.
        await garage.syncNotifications()
    }

    /// Works offline too, since it uses the data already on the device.
    private func exportAllData() {
        do {
            let files = try DataExporter.exportAll(vehicles: garage.vehicles, records: garage.records, reminders: garage.reminders)
            sharedFiles = SharedFiles(urls: files)
            errorMessage = nil
        } catch {
            errorMessage = "Couldn't create the export files."
        }
    }

    private func deleteAccount() async {
        isDeleting = true
        errorMessage = nil
        do {
            // When it finishes, the session ends and the app goes back to Sign In.
            try await session.deleteAccount()
        } catch {
            errorMessage = ErrorMessages.message(for: error)
        }
        isDeleting = false
    }
}

#Preview {
    SettingsView()
        .environment(SessionStore(state: .signedIn(userID: UUID(), email: "preston@example.com")))
        .environment(GarageStore.preview)
}
