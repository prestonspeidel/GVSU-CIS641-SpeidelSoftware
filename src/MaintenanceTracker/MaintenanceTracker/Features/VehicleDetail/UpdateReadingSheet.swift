//
//  UpdateReadingSheet.swift
//  MaintenanceTracker
//
//  Update a vehicle's mileage or engine hours (mockup 7).
//  Warns about a lower reading, and asks before saving a suspiciously large jump.
//

import SwiftUI

struct UpdateReadingSheet: View {
    let vehicle: Vehicle
    let onSaved: (Toast) -> Void

    @Environment(GarageStore.self) private var garage
    @Environment(\.dismiss) private var dismiss

    @State private var readingText: String
    @State private var isSaving = false
    @State private var errorMessage: String?
    @State private var isConfirmingBigJump = false
    @FocusState private var isFieldFocused: Bool

    init(vehicle: Vehicle, onSaved: @escaping (Toast) -> Void) {
        self.vehicle = vehicle
        self.onSaved = onSaved
        _readingText = State(initialValue: vehicle.currentReading.map { ReadingFormatter.number($0) } ?? "")
    }

    private var unit: UsageUnit {
        vehicle.usageUnit
    }

    private var title: String {
        unit == .hours ? "Update Engine Hours" : "Update Mileage"
    }

    private var newReading: Double? {
        guard let reading = NumberInput.parse(readingText), reading >= 0, reading < VehicleDraft.maximumReading else {
            return nil
        }
        return reading
    }

    private var canSave: Bool {
        newReading != nil && newReading != vehicle.currentReading && !isSaving
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    HStack(alignment: .firstTextBaseline) {
                        TextField("0", text: $readingText)
                            .font(.system(size: 40, weight: .bold))
                            .monospacedDigit()
                            .keyboardType(.decimalPad)
                            .focused($isFieldFocused)
                            .accessibilityLabel(unit == .hours ? "Engine hours" : "Mileage")
                        Text(unit.abbreviation)
                            .font(.title2.weight(.semibold))
                            .foregroundStyle(.secondary)
                    }
                } footer: {
                    footer
                }
            }
            .navigationTitle(title)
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
                            saveTapped()
                        }
                        .disabled(!canSave)
                    }
                }
            }
            .alert(bigJumpQuestion, isPresented: $isConfirmingBigJump) {
                Button("Save Anyway") {
                    Task { await save() }
                }
                Button("Fix It", role: .cancel) {
                    isFieldFocused = true
                }
            }
            .onAppear {
                isFieldFocused = true
            }
        }
        .presentationDetents([.medium])
    }

    @ViewBuilder
    private var footer: some View {
        if let errorMessage {
            ErrorMessage(text: errorMessage)
        } else if let newReading, ReadingCheck.isLower(newReading, than: vehicle.currentReading) {
            Label {
                Text("Lower than the last reading. \(lastSavedText) Saving will replace it — check for a typo first.")
            } icon: {
                Image(systemName: "exclamationmark.triangle.fill")
            }
            .foregroundStyle(Theme.orange)
        } else if !readingText.isEmpty && newReading == nil {
            Text("Enter a number.")
                .foregroundStyle(Theme.red)
        }
    }

    /// "Last saved: 85,214 mi on Oct 11."
    private var lastSavedText: String {
        let reading = ReadingFormatter.text(for: vehicle.currentReading, unit: unit)
        guard let date = vehicle.readingUpdatedAt else {
            return "Last saved: \(reading)."
        }
        return "Last saved: \(reading) on \(date.formatted(.dateTime.month(.abbreviated).day()))."
    }

    /// "That's 12,000 mi more than last time. Is that right?"
    private var bigJumpQuestion: String {
        let increase = (newReading ?? 0) - (vehicle.currentReading ?? 0)
        return "That's \(ReadingFormatter.text(for: increase, unit: unit)) more than last time. Is that right?"
    }

    private func saveTapped() {
        guard let newReading else {
            return
        }
        if ReadingCheck.isBigJump(from: vehicle.currentReading, to: newReading, unit: unit) {
            isConfirmingBigJump = true
        } else {
            Task { await save() }
        }
    }

    private func save() async {
        guard let newReading else {
            return
        }
        isSaving = true
        errorMessage = nil

        do {
            try await garage.updateReading(of: vehicle, to: newReading)
            onSaved(Toast(title: unit == .hours ? "Engine hours updated" : "Mileage updated", subtitle: ReadingFormatter.text(for: newReading, unit: unit)))
            dismiss()
        } catch {
            errorMessage = ErrorMessages.message(for: error)
            isSaving = false
        }
    }
}

#Preview {
    Color.clear
        .sheet(isPresented: .constant(true)) {
            UpdateReadingSheet(vehicle: .sample(), onSaved: { _ in })
        }
        .environment(GarageStore.preview)
}
