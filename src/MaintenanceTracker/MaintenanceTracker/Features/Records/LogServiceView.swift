//
//  LogServiceView.swift
//  MaintenanceTracker
//
//  Log a service (mockup 8a), edit one from History, or complete a reminder (mockup 8b).
//  Covers the Add, Edit and Delete Maintenance Record and Mark Maintenance Complete use cases.
//
//  The date starts as today and the reading as the vehicle's current reading, so most
//  services only need a title and a cost.
//

import SwiftUI

struct LogServiceView: View {
    enum Mode {
        case add
        case edit(MaintenanceRecord)
        case complete(MaintenanceReminder)
    }

    let vehicle: Vehicle
    let mode: Mode
    /// Called when the sheet is done. Whoever opened it closes it and shows the toast.
    let onFinished: (Toast) -> Void

    @Environment(GarageStore.self) private var garage
    @Environment(\.dismiss) private var dismiss

    @State private var draft: RecordDraft
    @State private var originalDraft: RecordDraft
    @State private var wasFilledIn = false
    @State private var completesMatchingReminder = true
    @State private var remindNextTime = false
    @State private var nextDueDate = Calendar.current.date(byAdding: .month, value: 6, to: .now) ?? .now
    @State private var nextDueReadingText = ""
    @State private var nextReminderOffer: NextReminderOffer?
    @State private var isSaving = false
    @State private var errorMessage: String?
    @State private var isConfirmingDiscard = false
    @State private var isConfirmingDelete = false

    /// The "Schedule next?" question shown after completing a repeating reminder (mockup 8c).
    struct NextReminderOffer {
        let completedReminder: MaintenanceReminder
        let plan: NextReminderPlanner.Plan
        let toast: Toast
    }

    init(vehicle: Vehicle, mode: Mode = .add, onFinished: @escaping (Toast) -> Void) {
        self.vehicle = vehicle
        self.mode = mode
        self.onFinished = onFinished

        var startingDraft: RecordDraft
        switch mode {
        case .add:
            startingDraft = RecordDraft(vehicle: vehicle)
        case .edit(let record):
            startingDraft = RecordDraft(record: record, vehicle: vehicle)
        case .complete(let reminder):
            startingDraft = RecordDraft(vehicle: vehicle)
            startingDraft.title = reminder.title
        }
        _draft = State(initialValue: startingDraft)
        _originalDraft = State(initialValue: startingDraft)
    }

    // MARK: - What this sheet is doing

    private var existingRecord: MaintenanceRecord? {
        if case .edit(let record) = mode {
            return record
        }
        return nil
    }

    /// An open reminder with the same title as what's being logged.
    private var matchingReminder: MaintenanceReminder? {
        guard case .add = mode else {
            return nil
        }
        return garage.openReminder(titled: draft.title, for: vehicle)
    }

    /// The reminder that saving will mark complete, if any.
    private var reminderToComplete: MaintenanceReminder? {
        switch mode {
        case .complete(let reminder): reminder
        case .add: completesMatchingReminder ? matchingReminder : nil
        case .edit: nil
        }
    }

    private var hasChanges: Bool {
        draft != originalDraft || remindNextTime
    }

    private var nextDueReadingIsValid: Bool {
        nextDueReadingText.isEmpty || (NumberInput.parse(nextDueReadingText) ?? -1) > 0
    }

    private var canSave: Bool {
        guard draft.isValid else {
            return false
        }
        if existingRecord != nil {
            return hasChanges
        }
        return !remindNextTime || nextDueReadingIsValid
    }

    private var title: String {
        switch mode {
        case .add: "Log Service"
        case .edit: "Edit Service"
        case .complete(let reminder): "Complete: \(reminder.title)"
        }
    }

    // MARK: - Body

    var body: some View {
        NavigationStack {
            Form {
                if case .complete(let reminder) = mode {
                    CompletingReminderSection(reminder: reminder, unit: vehicle.usageUnit, wasFilledIn: wasFilledIn)
                }
                RecordFormSections(draft: $draft, vehicle: vehicle, existingRecord: existingRecord)

                if let matchingReminder {
                    Section {
                        Toggle("Mark \u{201C}\(matchingReminder.title)\u{201D} reminder complete", isOn: $completesMatchingReminder)
                    } footer: {
                        Text("It was due \(ReminderText.description(for: matchingReminder, unit: vehicle.usageUnit)).")
                            .foregroundStyle(Theme.secondaryText)
                    }
                }

                if case .add = mode, reminderToComplete == nil {
                    NextServiceSection(isOn: $remindNextTime, dueDate: $nextDueDate, dueReadingText: $nextDueReadingText, vehicle: vehicle)
                }

                if let errorMessage {
                    Section {
                        ErrorMessage(text: errorMessage)
                    }
                }
                if existingRecord != nil {
                    Section {
                        Button("Delete Service", role: .destructive) {
                            isConfirmingDelete = true
                        }
                    }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { toolbarContent }
            .interactiveDismissDisabled(hasChanges || isSaving)
            .disabled(isSaving)
            .onAppear(perform: fillInFromLastTime)
            .confirmationDialog("Discard changes?", isPresented: $isConfirmingDiscard, titleVisibility: .visible) {
                Button("Discard Changes", role: .destructive) {
                    dismiss()
                }
                Button("Keep Editing", role: .cancel) {}
            }
            .confirmationDialog("Delete this service record?", isPresented: $isConfirmingDelete, titleVisibility: .visible) {
                Button("Delete Service", role: .destructive) {
                    Task { await deleteRecord() }
                }
            }
            .alert(nextReminderQuestion, isPresented: isOfferingNextReminder, presenting: nextReminderOffer) { offer in
                Button("Schedule") {
                    Task { await scheduleNext(offer) }
                }
                Button("Not Now", role: .cancel) {
                    onFinished(offer.toast)
                }
            } message: { offer in
                Text(nextReminderMessage(for: offer))
            }
        }
    }

    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        ToolbarItem(placement: .principal) {
            VStack(spacing: 0) {
                Text(title)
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
                Button(reminderToComplete == nil ? "Save" : "Complete") {
                    Task { await save() }
                }
                .disabled(!canSave)
            }
        }
    }

    // MARK: - Actions

    /// When completing a reminder, copy the cost and notes from the last time it was done.
    private func fillInFromLastTime() {
        guard case .complete(let reminder) = mode, !wasFilledIn,
              let lastRecord = RecordDraft.lastRecord(titled: reminder.title, in: garage.records(for: vehicle))
        else {
            return
        }
        draft.fillIn(from: lastRecord)
        originalDraft = draft
        wasFilledIn = true
    }

    private func save() async {
        guard canSave else {
            return
        }
        isSaving = true
        errorMessage = nil
        let fields = draft.fields(vehicleID: vehicle.id)

        do {
            if let existingRecord {
                try await garage.updateRecord(existingRecord, with: fields)
                onFinished(Toast(title: "Changes saved", subtitle: fields.title))
            } else if let reminder = reminderToComplete {
                try await complete(reminder, with: fields)
            } else {
                try await logNewService(fields)
            }
        } catch {
            // Keep the sheet open with everything the user typed.
            errorMessage = ErrorMessages.message(for: error)
            isSaving = false
        }
    }

    private func complete(_ reminder: MaintenanceReminder, with fields: RecordFields) async throws {
        let record = try await garage.completeReminder(reminder, with: fields)
        let toast = Toast(title: "Marked complete", subtitle: "\(record.title) · \(vehicle.name)")

        guard reminder.repeats else {
            onFinished(toast)
            return
        }
        let plan = NextReminderPlanner.plan(
            for: reminder,
            serviceDate: record.serviceDate,
            serviceReading: record.reading ?? vehicle.currentReading,
            unit: vehicle.usageUnit
        )
        nextReminderOffer = NextReminderOffer(completedReminder: reminder, plan: plan, toast: toast)
    }

    private func logNewService(_ fields: RecordFields) async throws {
        let readingBefore = vehicle.currentReading
        let record = try await garage.logService(fields)

        if remindNextTime {
            let nextReminder = ReminderFields(
                vehicleID: vehicle.id,
                title: fields.title,
                dueDate: ServiceDate.string(from: nextDueDate),
                dueReading: NumberInput.parse(nextDueReadingText)
            )
            try await garage.addReminder(nextReminder)
        }

        onFinished(Toast(title: "Service logged", subtitle: "\(record.title) · \(vehicle.name)") { [garage] in
            Task { try? await garage.undoLogService(record, previousReading: readingBefore) }
        })
    }

    private func deleteRecord() async {
        guard let existingRecord else {
            return
        }
        isSaving = true
        do {
            try await garage.deleteRecord(existingRecord)
            onFinished(Toast(title: "Service deleted", subtitle: existingRecord.title))
        } catch {
            errorMessage = ErrorMessages.message(for: error)
            isSaving = false
        }
    }

    // MARK: - Schedule next

    private var isOfferingNextReminder: Binding<Bool> {
        Binding(
            get: { nextReminderOffer != nil },
            set: { isShowing in
                if !isShowing {
                    nextReminderOffer = nil
                }
            }
        )
    }

    private var nextReminderQuestion: String {
        guard let reminder = nextReminderOffer?.completedReminder else {
            return ""
        }
        return "Schedule next \(reminder.title.lowercased())?"
    }

    /// "Apr 23 or 90,200 mi, whichever first. Based on your interval: every 6 mo or 5,000 mi."
    private func nextReminderMessage(for offer: NextReminderOffer) -> String {
        var next = offer.completedReminder
        next.dueDate = offer.plan.dueDate
        next.dueReading = offer.plan.dueReading
        next.repeatMonths = nil
        next.repeatReading = nil

        let when = ReminderText.description(for: next, unit: vehicle.usageUnit)
        let interval = ReminderText.repeatText(for: offer.completedReminder, unit: vehicle.usageUnit)?
            .replacingOccurrences(of: "repeats ", with: "") ?? ""
        return "\(when). Based on your interval: \(interval)."
    }

    private func scheduleNext(_ offer: NextReminderOffer) async {
        do {
            try await garage.scheduleNext(after: offer.completedReminder, plan: offer.plan)
            var toast = offer.toast
            toast.subtitle = "Next \(offer.completedReminder.title.lowercased()) scheduled"
            onFinished(toast)
        } catch {
            errorMessage = "Marked complete, but the next reminder couldn't be scheduled. Add it from Upcoming."
            isSaving = false
        }
    }
}

#Preview("Log Service") {
    let garage = GarageStore.preview
    return LogServiceView(vehicle: garage.vehicles[1], onFinished: { _ in })
        .environment(garage)
}

#Preview("Complete") {
    let garage = GarageStore.preview
    return LogServiceView(vehicle: garage.vehicles[1], mode: .complete(garage.reminders[0]), onFinished: { _ in })
        .environment(garage)
}
