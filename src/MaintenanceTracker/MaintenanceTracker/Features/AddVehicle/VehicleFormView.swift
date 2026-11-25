//
//  VehicleFormView.swift
//  MaintenanceTracker
//
//  Step 2 of Add Vehicle (mockups 3b and 3c), also used for Edit Vehicle.
//  Boats ask for engine hours, road vehicles for mileage, and trailers for neither.
//

import SwiftUI

struct VehicleFormView: View {
    enum Mode {
        case add(VehicleType)
        case edit(Vehicle)
    }

    let mode: Mode
    /// Called after saving. Whoever opened the form closes it and shows the toast.
    let onSaved: (Toast) -> Void

    @Environment(GarageStore.self) private var garage
    @Environment(\.dismiss) private var dismiss

    @State private var draft: VehicleDraft
    @State private var photo: PhotoChange = .keep
    @State private var isSaving = false
    @State private var errorMessage: String?
    @State private var isConfirmingDiscard = false
    @FocusState private var isNameFocused: Bool

    /// The form as it started, used to tell whether anything changed.
    private let originalDraft: VehicleDraft

    init(mode: Mode, onSaved: @escaping (Toast) -> Void) {
        self.mode = mode
        self.onSaved = onSaved

        let startingDraft = switch mode {
        case .add(let type): VehicleDraft(type: type)
        case .edit(let vehicle): VehicleDraft(vehicle: vehicle)
        }
        originalDraft = startingDraft
        _draft = State(initialValue: startingDraft)
    }

    private var existingVehicle: Vehicle? {
        if case .edit(let vehicle) = mode {
            return vehicle
        }
        return nil
    }

    private var isEditing: Bool {
        existingVehicle != nil
    }

    private var hasChanges: Bool {
        draft != originalDraft || !photo.isKeep
    }

    var body: some View {
        Form {
            VehicleImageSection(
                vehicleName: draft.name,
                existingVehicle: existingVehicle,
                symbol: $draft.symbol,
                color: $draft.color,
                photo: $photo
            )
            requiredSection
            optionalSection
            if draft.type == .boat && !isEditing {
                trailerSection
            }
            notesSection
            if let errorMessage {
                Section {
                    ErrorMessage(text: errorMessage)
                }
            }
        }
        .navigationTitle(isEditing ? "Edit Vehicle" : "New \(draft.type.displayName)")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .toolbar { toolbarButtons }
        .interactiveDismissDisabled(hasChanges || isSaving)
        .disabled(isSaving)
        .confirmationDialog("Discard changes?", isPresented: $isConfirmingDiscard, titleVisibility: .visible) {
            Button("Discard Changes", role: .destructive) {
                dismiss()
            }
            Button("Keep Editing", role: .cancel) {}
        }
        .onAppear {
            if !isEditing {
                isNameFocused = true
            }
        }
    }

    // MARK: - Sections

    private var requiredSection: some View {
        Section {
            LabeledContent("Name") {
                TextField("", text: $draft.name, prompt: RequiredPrompt.text)
                    .multilineTextAlignment(.trailing)
                    .focused($isNameFocused)
            }
            if !draft.name.isEmpty, let nameError = draft.nameError {
                FieldHint(text: nameError, isWarning: true)
            }

            if isEditing && draft.type.isRoadVehicle {
                Picker("Type", selection: $draft.type) {
                    ForEach(VehicleType.roadTypes, id: \.self) { type in
                        Text(type.displayName)
                    }
                }
            }

            if draft.tracksReading {
                readingRows
            }
        } header: {
            SectionTitle("Required")
        }
    }

    @ViewBuilder
    private var readingRows: some View {
        if !isEditing && draft.type.unitChoices.count > 1 {
            // A menu picker (not segmented) so it grows with the user's text size.
            Picker("Tracks", selection: $draft.unit) {
                ForEach(draft.type.unitChoices, id: \.self) { unit in
                    Text(unit.name)
                }
            }
        }

        LabeledContent(draft.unit.readingLabel) {
            HStack(spacing: 4) {
                TextField("", text: $draft.readingText, prompt: RequiredPrompt.text)
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.trailing)
                Text(draft.unit.abbreviation)
                    .foregroundStyle(Theme.secondaryText)
            }
        }

        if !draft.readingText.isEmpty, let readingError = draft.readingError {
            FieldHint(text: readingError, isWarning: true)
        } else if let lowerReadingWarning {
            FieldHint(text: lowerReadingWarning, isWarning: true)
        } else if isEditing {
            FieldHint(text: "The unit can't be changed after a vehicle is added.", isWarning: false)
        }
    }

    private var optionalSection: some View {
        Section {
            LabeledContent("Year") {
                TextField("2020", text: $draft.yearText)
                    .keyboardType(.numberPad)
                    .multilineTextAlignment(.trailing)
            }
            if let yearError = draft.yearError {
                FieldHint(text: yearError, isWarning: true)
            }

            LabeledContent("Make") {
                TextField("Optional", text: $draft.make)
                    .multilineTextAlignment(.trailing)
            }
            LabeledContent("Model") {
                TextField("Optional", text: $draft.model)
                    .multilineTextAlignment(.trailing)
            }
            LabeledContent(draft.type == .boat ? "Hull ID" : "VIN") {
                TextField("Optional", text: $draft.identifier)
                    .multilineTextAlignment(.trailing)
                    .textInputAutocapitalization(.characters)
                    .autocorrectionDisabled()
            }
        } header: {
            SectionTitle("Optional")
        }
    }

    private var trailerSection: some View {
        Section {
            Toggle("Has a trailer", isOn: $draft.hasTrailer)
        } footer: {
            Text("Adds a Trailer under this boat with its own date-based reminders.")
                .foregroundStyle(Theme.secondaryText)
        }
    }

    private var notesSection: some View {
        Section {
            TextField("Oil type, tire size, where you bought it…", text: $draft.notes, axis: .vertical)
                .lineLimit(3...8)
                .accessibilityLabel("Notes")
        } header: {
            SectionTitle("Notes")
        }
    }

    @ToolbarContentBuilder
    private var toolbarButtons: some ToolbarContent {
        ToolbarItem(placement: .cancellationAction) {
            Button(isEditing ? "Cancel" : "Back") {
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
                .disabled(!draft.isValid)
            }
        }
    }

    // MARK: - Saving

    /// Warns when an edit lowers the reading, which is usually a typo.
    private var lowerReadingWarning: String? {
        guard let existingVehicle,
              let oldReading = existingVehicle.currentReading,
              let newReading = NumberInput.parse(draft.readingText),
              newReading < oldReading
        else {
            return nil
        }
        let oldText = ReadingFormatter.text(for: oldReading, unit: existingVehicle.usageUnit)
        return "Lower than the last reading (\(oldText)). Check for a typo."
    }

    private func save() async {
        guard draft.isValid else {
            return
        }
        isSaving = true
        errorMessage = nil

        do {
            let result: GarageStore.SaveResult
            if let existingVehicle {
                result = try await garage.updateVehicle(existingVehicle, with: draft.fields, photo: photo)
            } else {
                var newPhoto: UIImage?
                if case .replace(let image) = photo {
                    newPhoto = image
                }
                result = try await garage.addVehicle(draft.fields, photo: newPhoto, addTrailer: draft.hasTrailer)
            }
            onSaved(toast(for: result))
        } catch {
            // Keep the sheet open with everything the user typed.
            errorMessage = ErrorMessages.message(for: error)
            isSaving = false
        }
    }

    private func toast(for result: GarageStore.SaveResult) -> Toast {
        let title = isEditing ? "Changes saved" : "Vehicle added"
        if result.photoUploadFailed {
            return Toast(title: title, subtitle: "The photo didn't upload. Try again from Edit.")
        }
        return Toast(title: title, subtitle: result.vehicle.name)
    }
}

/// A small line of help or warning text under a form field.
private struct FieldHint: View {
    let text: String
    let isWarning: Bool

    var body: some View {
        Text(text)
            .font(.footnote)
            .foregroundStyle(isWarning ? Theme.red : .secondary)
    }
}

#Preview("Add SUV") {
    NavigationStack {
        VehicleFormView(mode: .add(.suv), onSaved: { _ in })
    }
    .environment(GarageStore.preview)
}

#Preview("Add Boat") {
    NavigationStack {
        VehicleFormView(mode: .add(.boat), onSaved: { _ in })
    }
    .environment(GarageStore.preview)
}

/// The "Required" hint inside empty required fields, in a gray that's easy to read
/// (the system's placeholder gray is very light).
private enum RequiredPrompt {
    static var text: Text {
        Text("Required").foregroundStyle(Theme.secondaryText)
    }
}
