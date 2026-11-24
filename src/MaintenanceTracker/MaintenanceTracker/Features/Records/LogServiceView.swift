//
//  LogServiceView.swift
//  MaintenanceTracker
//
//  Log a service (mockup 8a), or edit one from History. Covers the Add, Edit and Delete
//  Maintenance Record use cases. The date starts as today and the reading as the
//  vehicle's current reading, so most services only need a title and a cost.
//

import SwiftUI

struct LogServiceView: View {
    enum Mode {
        case add
        case edit(MaintenanceRecord)
    }

    let vehicle: Vehicle
    let mode: Mode
    /// Called after saving or deleting. Whoever opened the sheet closes it and shows the toast.
    let onFinished: (Toast) -> Void

    @Environment(GarageStore.self) private var garage
    @Environment(\.dismiss) private var dismiss

    @State private var draft: RecordDraft
    @State private var isSaving = false
    @State private var errorMessage: String?
    @State private var isConfirmingDiscard = false
    @State private var isConfirmingDelete = false

    private let originalDraft: RecordDraft

    init(vehicle: Vehicle, mode: Mode = .add, onFinished: @escaping (Toast) -> Void) {
        self.vehicle = vehicle
        self.mode = mode
        self.onFinished = onFinished

        let startingDraft = switch mode {
        case .add: RecordDraft(vehicle: vehicle)
        case .edit(let record): RecordDraft(record: record, vehicle: vehicle)
        }
        originalDraft = startingDraft
        _draft = State(initialValue: startingDraft)
    }

    private var existingRecord: MaintenanceRecord? {
        if case .edit(let record) = mode {
            return record
        }
        return nil
    }

    private var hasChanges: Bool {
        draft != originalDraft
    }

    private var recentTitles: [String] {
        RecentTitles.titles(from: garage.records(for: vehicle))
    }

    var body: some View {
        NavigationStack {
            Form {
                titleSection
                detailsSection
                Section("Notes") {
                    TextField("Brand, part numbers, shop…", text: $draft.notes, axis: .vertical)
                        .lineLimit(3...8)
                        .accessibilityLabel("Notes")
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
        }
    }

    // MARK: - Sections

    private var titleSection: some View {
        Section {
            TextField("What did you do?", text: $draft.title)
                .accessibilityLabel("Title")
            if !recentTitles.isEmpty {
                TitleChips(titles: recentTitles, selection: $draft.title)
            }
        } header: {
            Text("Title")
        } footer: {
            if !draft.title.isEmpty, let titleError = draft.titleError {
                Text(titleError)
                    .foregroundStyle(Theme.red)
            }
        }
    }

    private var detailsSection: some View {
        Section {
            DatePicker("Date", selection: $draft.date, in: ...Date.now, displayedComponents: .date)

            if draft.tracksReading {
                LabeledContent(vehicle.usageUnit == .hours ? "Engine Hours" : "Mileage") {
                    HStack(spacing: 4) {
                        TextField("Optional", text: $draft.readingText)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                        Text(vehicle.usageUnit.abbreviation)
                            .foregroundStyle(.secondary)
                    }
                }
            }

            LabeledContent("Cost") {
                TextField("0.00", text: $draft.costText)
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.trailing)
            }
        } footer: {
            detailsFooter
        }
    }

    @ViewBuilder
    private var detailsFooter: some View {
        if let readingError = draft.readingError {
            Text(readingError)
                .foregroundStyle(Theme.red)
        } else if let costError = draft.costError {
            Text(costError)
                .foregroundStyle(Theme.red)
        } else if let earlierRecord = earlierRecordWithHigherReading {
            let earlierReading = ReadingFormatter.text(for: earlierRecord.reading, unit: vehicle.usageUnit)
            Text("Lower than the \(earlierReading) logged on \(ServiceDate.displayText(for: earlierRecord.serviceDate)). Check for a typo.")
                .foregroundStyle(Theme.orange)
        }
    }

    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        ToolbarItem(placement: .principal) {
            VStack(spacing: 0) {
                Text(existingRecord == nil ? "Log Service" : "Edit Service")
                    .font(.headline)
                Text(vehicle.name)
                    .font(.caption)
                    .foregroundStyle(.secondary)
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
                .disabled(!draft.isValid || (existingRecord != nil && !hasChanges))
            }
        }
    }

    // MARK: - Saving

    private var earlierRecordWithHigherReading: MaintenanceRecord? {
        guard let reading = draft.reading else {
            return nil
        }
        let otherRecords = garage.records(for: vehicle).filter { $0.id != existingRecord?.id }
        return ReadingCheck.earlierRecordWithHigherReading(
            than: reading,
            on: ServiceDate.string(from: draft.date),
            in: otherRecords
        )
    }

    private func save() async {
        guard draft.isValid else {
            return
        }
        isSaving = true
        errorMessage = nil
        let fields = draft.fields(vehicleID: vehicle.id)

        do {
            if let existingRecord {
                try await garage.updateRecord(existingRecord, with: fields)
                onFinished(Toast(title: "Changes saved", subtitle: fields.title))
            } else {
                let readingBefore = vehicle.currentReading
                let record = try await garage.logService(fields)
                onFinished(Toast(title: "Service logged", subtitle: "\(record.title) · \(vehicle.name)") { [garage] in
                    Task { try? await garage.undoLogService(record, previousReading: readingBefore) }
                })
            }
        } catch {
            // Keep the sheet open with everything the user typed.
            errorMessage = ErrorMessages.message(for: error)
            isSaving = false
        }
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
}

#Preview("Log Service") {
    let garage = GarageStore.preview
    return LogServiceView(vehicle: garage.vehicles[1], onFinished: { _ in })
        .environment(garage)
}
