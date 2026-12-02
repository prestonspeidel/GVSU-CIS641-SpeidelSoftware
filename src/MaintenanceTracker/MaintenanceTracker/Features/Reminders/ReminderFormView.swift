//
//  ReminderFormView.swift
//  MaintenanceTracker
//
//  Add or edit a reminder (mockup 9). It can be due by a date, a reading, or both,
//  and can repeat on an interval the user enters. A live preview shows what status
//  it will have right after saving.
//

import SwiftUI

struct ReminderFormView: View {
    let vehicle: Vehicle
    /// Set when editing an existing reminder.
    var reminder: MaintenanceReminder?
    /// Called after saving or deleting. Whoever opened the sheet closes it and shows the toast.
    let onFinished: (Toast) -> Void

    @Environment(GarageStore.self) private var garage
    @Environment(\.dismiss) private var dismiss

    @State private var draft: ReminderDraft
    @State private var isSaving = false
    @State private var errorMessage: String?
    @State private var isConfirmingDiscard = false
    @State private var isConfirmingDelete = false

    private let originalDraft: ReminderDraft

    init(vehicle: Vehicle, reminder: MaintenanceReminder? = nil, onFinished: @escaping (Toast) -> Void) {
        self.vehicle = vehicle
        self.reminder = reminder
        self.onFinished = onFinished
        let startingDraft = reminder.map { ReminderDraft(reminder: $0, vehicle: vehicle) } ?? ReminderDraft(vehicle: vehicle)
        originalDraft = startingDraft
        _draft = State(initialValue: startingDraft)
    }

    private var hasChanges: Bool {
        draft != originalDraft
    }

    private var unit: UsageUnit {
        vehicle.usageUnit
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Tire Rotation", text: $draft.title)
                        .accessibilityLabel("Title")
                } header: {
                    SectionTitle("Title")
                }
                dueSection
                ReminderRepeatSection(draft: $draft, unit: unit)
                Section {
                    TextField("Optional", text: $draft.notes, axis: .vertical)
                        .lineLimit(2...6)
                        .accessibilityLabel("Notes")
                } header: {
                    SectionTitle("Notes")
                }
                if let errorMessage {
                    Section {
                        ErrorMessage(text: errorMessage)
                    }
                }
                if reminder != nil {
                    Section {
                        Button("Delete Reminder", role: .destructive) {
                            isConfirmingDelete = true
                        }
                    }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { toolbarContent }
            .interactiveDismissDisabled(hasChanges || isSaving)
            .disabled(isSaving)
            .confirmationDialog("Discard changes?", isPresented: $isConfirmingDiscard, titleVisibility: .visible) {
                Button("Discard Changes", role: .destructive) {
                    dismiss()
                }
                Button("Keep Editing", role: .cancel) {}
            }
            .confirmationDialog("Delete this reminder?", isPresented: $isConfirmingDelete, titleVisibility: .visible) {
                Button("Delete Reminder", role: .destructive) {
                    Task { await delete() }
                }
            }
        }
    }

    // MARK: - Due by

    private var dueSection: some View {
        Section {
            Toggle("Date", isOn: $draft.hasDueDate)
            if draft.hasDueDate {
                DatePicker("Due date", selection: $draft.dueDate, displayedComponents: .date)
                QuickPickRow(options: [("3 mo", 3), ("6 mo", 6), ("1 yr", 12)]) { months in
                    draft.dueDate = Calendar.current.date(byAdding: .month, value: months, to: .now) ?? .now
                }
            }

            if draft.tracksReading {
                Toggle(unit == .hours ? "Engine Hours" : "Mileage", isOn: $draft.hasDueReading)
                if draft.hasDueReading {
                    LabeledContent("At") {
                        HStack(spacing: 4) {
                            TextField(ReadingFormatter.number(vehicle.currentReading ?? 0), text: $draft.dueReadingText)
                                .keyboardType(.decimalPad)
                                .multilineTextAlignment(.trailing)
                            Text(unit.abbreviation)
                                .foregroundStyle(Theme.secondaryText)
                        }
                    }
                    QuickPickRow(options: readingSteps.map { ("+\(ReadingFormatter.number($0))", Int($0)) }) { step in
                        let start = vehicle.currentReading ?? 0
                        draft.dueReadingText = ReadingFormatter.number(start + Double(step))
                    }
                }
            }
        } header: {
            SectionTitle("Due by")
        } footer: {
            dueFooter
        }
    }

    /// Quick amounts to add to the current reading, e.g. "+5,000".
    private var readingSteps: [Double] {
        unit == .hours ? [25, 50, 100] : [1_000, 5_000, 10_000]
    }

    @ViewBuilder
    private var dueFooter: some View {
        if let dueError = draft.dueError, hasChanges {
            Text(dueError)
                .foregroundStyle(Theme.red)
        } else if draft.isValid {
            let preview = draft.previewReminder(vehicleID: vehicle.id)
            let status = ReminderStatusCalculator.status(of: preview, currentReading: vehicle.currentReading, unit: unit)
            Text("Reminds you at whichever comes first. Shows as \(status.title) right now.")
                .foregroundStyle(Theme.secondaryText)
        } else {
            Text("Reminds you at whichever comes first.")
                .foregroundStyle(Theme.secondaryText)
        }
    }

    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        ToolbarItem(placement: .principal) {
            VStack(spacing: 0) {
                Text(reminder == nil ? "Add Reminder" : "Edit Reminder")
                    .font(.headline)
                Text(vehicle.name)
                    .font(.caption)
                    .foregroundStyle(Theme.secondaryText)
            }
        }
        ToolbarItem(placement: .cancellationAction) {
            Button("Cancel") {
                if hasChanges {
                    isConfirmingDiscard = true
                } else {
                    dismiss()
                }
            }
        }
        ToolbarItem(placement: .confirmationAction) {
            if isSaving {
                ProgressView()
            } else {
                Button("Save") {
                    Task { await save() }
                }
                .disabled(!draft.isValid || (reminder != nil && !hasChanges))
            }
        }
    }

    // MARK: - Saving

    private func save() async {
        guard draft.isValid else {
            return
        }
        isSaving = true
        errorMessage = nil
        let fields = draft.fields(vehicleID: vehicle.id)

        do {
            if let reminder {
                try await garage.updateReminder(reminder, with: fields)
                onFinished(Toast(title: "Reminder saved", subtitle: fields.title))
            } else {
                try await garage.addReminder(fields)
                onFinished(Toast(title: "Reminder added", subtitle: "\(fields.title) · \(vehicle.name)"))
            }

            // Ask for notification permission when it's clearly useful: the first time a
            // reminder is saved, not at launch. Then schedule with the answer.
            await NotificationScheduler().requestPermissionIfNeeded()
            await garage.syncNotifications()
        } catch {
            // Keep the sheet open with everything the user typed.
            errorMessage = ErrorMessages.message(for: error)
            isSaving = false
        }
    }

    private func delete() async {
        guard let reminder else {
            return
        }
        isSaving = true
        do {
            try await garage.deleteReminder(reminder)
            onFinished(Toast(title: "Reminder deleted", subtitle: reminder.title))
        } catch {
            errorMessage = ErrorMessages.message(for: error)
            isSaving = false
        }
    }
}

/// A row of small buttons that fill in a common value, like "3 mo · 6 mo · 1 yr".
private struct QuickPickRow: View {
    let options: [(label: String, value: Int)]
    let onPick: (Int) -> Void

    var body: some View {
        HStack(spacing: 8) {
            ForEach(options, id: \.label) { option in
                Button(option.label) {
                    onPick(option.value)
                }
                .buttonStyle(.bordered)
                .font(.subheadline)
            }
        }
        // Keeps each button tappable on its own inside a Form row.
        .buttonStyle(.borderless)
    }
}

#Preview {
    ReminderFormView(vehicle: GarageStore.preview.vehicles[1], onFinished: { _ in })
        .environment(GarageStore.preview)
}
