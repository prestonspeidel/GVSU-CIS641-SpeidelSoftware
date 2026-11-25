//
//  HistorySection.swift
//  MaintenanceTracker
//
//  The History tab of the vehicle detail screen (mockup 5b): past services grouped by year,
//  newest first, with a total for each year and a search field.
//  Tap a service to edit it; long-press for Edit or Delete.
//

import SwiftUI

struct HistorySection: View {
    let vehicle: Vehicle
    let onToast: (Toast) -> Void

    @Environment(GarageStore.self) private var garage
    @State private var searchText = ""
    @State private var editingRecord: MaintenanceRecord?
    @State private var deletingRecord: MaintenanceRecord?

    private var records: [MaintenanceRecord] {
        garage.records(for: vehicle)
    }

    private var years: [HistoryYear] {
        HistoryGrouping.years(from: records, searchText: searchText)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            if records.isEmpty {
                EmptyTabMessage(
                    systemImage: "wrench.and.screwdriver",
                    title: "No service logged yet",
                    message: "Tap Log Service to add the first one."
                )
            } else {
                searchField

                if years.isEmpty {
                    Text("No services match \"\(searchText)\".")
                        .foregroundStyle(Theme.secondaryText)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                }

                ForEach(years) { year in
                    yearGroup(year)
                }
            }
        }
        .sheet(item: $editingRecord) { record in
            LogServiceView(vehicle: vehicle, mode: .edit(record)) { toast in
                editingRecord = nil
                onToast(toast)
            }
        }
        .confirmationDialog("Delete this service record?", isPresented: isConfirmingDelete, titleVisibility: .visible, presenting: deletingRecord) { record in
            Button("Delete \(record.title)", role: .destructive) {
                Task { await delete(record) }
            }
        }
    }

    private var searchField: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(Theme.secondaryText)
            TextField("Search service history", text: $searchText)
                .autocorrectionDisabled()
        }
        .padding(.horizontal, 12)
        .frame(minHeight: 40)
        .background(Theme.fieldBackground, in: Capsule())
    }

    private func yearGroup(_ year: HistoryYear) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(year.year)
                    .font(.headline)
                Spacer()
                Text("Total \(MoneyFormatter.shortText(for: year.total))")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Theme.secondaryText)
            }
            .padding(.horizontal, 6)
            .accessibilityElement(children: .combine)

            FieldGroup {
                ForEach(Array(year.records.enumerated()), id: \.element.id) { index, record in
                    if index > 0 {
                        RowDivider()
                    }
                    Button {
                        editingRecord = record
                    } label: {
                        RecordRow(record: record, unit: vehicle.usageUnit)
                    }
                    .buttonStyle(.plain)
                    .contextMenu {
                        Button("Edit", systemImage: "pencil") {
                            editingRecord = record
                        }
                        Button("Delete", systemImage: "trash", role: .destructive) {
                            deletingRecord = record
                        }
                    }
                }
            }
        }
    }

    /// True while the delete confirmation is showing; closing it clears the record.
    private var isConfirmingDelete: Binding<Bool> {
        Binding(
            get: { deletingRecord != nil },
            set: { isShowing in
                if !isShowing {
                    deletingRecord = nil
                }
            }
        )
    }

    private func delete(_ record: MaintenanceRecord) async {
        do {
            try await garage.deleteRecord(record)
            onToast(Toast(title: "Service deleted", subtitle: record.title))
        } catch {
            onToast(Toast(title: "Couldn't delete the service", subtitle: ErrorMessages.message(for: error)))
        }
    }
}

#Preview {
    let garage = GarageStore.preview
    return ScrollView {
        HistorySection(vehicle: garage.vehicles[1], onToast: { _ in })
            .padding()
    }
    .background(Theme.background)
    .environment(garage)
}
