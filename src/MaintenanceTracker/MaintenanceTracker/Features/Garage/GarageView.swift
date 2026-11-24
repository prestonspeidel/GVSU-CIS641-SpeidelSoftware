//
//  GarageView.swift
//  MaintenanceTracker
//
//  The Garage tab (mockups 2, 2b, 2c, 13a): every vehicle and boat, with filter chips,
//  search and sorting. Covers the View Vehicle List and Add Vehicle use cases.
//

import SwiftUI

struct GarageView: View {
    @Environment(GarageStore.self) private var garage

    @State private var filter: GarageFilter = .all
    @State private var searchText = ""
    @AppStorage("garageSortOrder") private var sortOrder: GarageSortOrder = .needsAttention

    @State private var isAddingVehicle = false
    @State private var editingVehicle: Vehicle?
    @State private var toast: Toast?
    @State private var actionError: String?

    /// True while there's an error to show; closing the alert clears the error.
    private var isShowingActionError: Binding<Bool> {
        Binding(
            get: { actionError != nil },
            set: { isShowing in
                if !isShowing {
                    actionError = nil
                }
            }
        )
    }

    private var shownVehicles: [Vehicle] {
        GarageSorter(filter: filter, searchText: searchText, sortOrder: sortOrder)
            .apply(to: garage.activeVehicles)
    }

    var body: some View {
        NavigationStack {
            content
                .background(Theme.background)
                .navigationTitle("Garage")
                .searchable(text: $searchText, prompt: "Search vehicles")
                .toolbar { toolbarButtons }
                .refreshable {
                    await garage.load()
                }
                .navigationDestination(for: Vehicle.ID.self) { vehicleID in
                    VehicleDetailView(vehicleID: vehicleID)
                }
        }
        .sheet(isPresented: $isAddingVehicle) {
            NavigationStack {
                VehicleTypePickerView { savedToast in
                    isAddingVehicle = false
                    toast = savedToast
                }
            }
        }
        .sheet(item: $editingVehicle) { vehicle in
            NavigationStack {
                VehicleFormView(mode: .edit(vehicle)) { savedToast in
                    editingVehicle = nil
                    toast = savedToast
                }
            }
        }
        .alert("Couldn't update the vehicle", isPresented: isShowingActionError) {
            Button("OK") {}
        } message: {
            Text(actionError ?? "")
        }
        .toast($toast)
    }

    // MARK: - Content

    @ViewBuilder
    private var content: some View {
        if garage.vehicles.isEmpty {
            switch garage.loadState {
            case .loaded:
                ScrollView {
                    EmptyGarageView {
                        isAddingVehicle = true
                    }
                }
            case .failed(let message):
                ContentUnavailableView {
                    Label("Can't load your garage", systemImage: "wifi.exclamationmark")
                } description: {
                    Text(message)
                } actions: {
                    Button("Try Again") {
                        Task { await garage.load() }
                    }
                }
            case .notLoaded, .loading:
                loadingList
            }
        } else {
            vehicleList
        }
    }

    private var vehicleList: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                FilterChips(selection: $filter)

                if case .failed(let message) = garage.loadState {
                    ErrorMessage(text: message)
                        .padding(.horizontal, Theme.Spacing.screenEdge)
                }

                summaryRow

                LazyVStack(spacing: Theme.Spacing.betweenCards) {
                    ForEach(shownVehicles) { vehicle in
                        vehicleLink(for: vehicle)
                    }
                }
                .padding(.horizontal, Theme.Spacing.screenEdge)

                if shownVehicles.isEmpty {
                    Text(searchText.isEmpty ? "No \(filter.pluralName) yet." : "No vehicles match \"\(searchText)\".")
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 24)
                }

                if !garage.archivedVehicles.isEmpty {
                    archivedLink
                }
            }
            .padding(.bottom, 24)
        }
    }

    private var summaryRow: some View {
        HStack {
            Text(shownVehicles.count == 1 ? "1 vehicle" : "\(shownVehicles.count) vehicles")
            Spacer()
            Text(sortOrder.title)
                .fontWeight(.semibold)
                .foregroundStyle(.tint)
        }
        .font(.subheadline)
        .foregroundStyle(.secondary)
        .padding(.horizontal, 22)
    }

    private func vehicleLink(for vehicle: Vehicle) -> some View {
        NavigationLink(value: vehicle.id) {
            VehicleCard(vehicle: vehicle, hasTrailer: garage.trailer(for: vehicle) != nil)
        }
        .buttonStyle(.plain)
        .contextMenu {
            Button("Edit", systemImage: "pencil") {
                editingVehicle = vehicle
            }
            Button("Archive", systemImage: "archivebox") {
                Task { await archive(vehicle) }
            }
        }
    }

    private var archivedLink: some View {
        NavigationLink {
            ArchivedListView()
        } label: {
            HStack(spacing: 12) {
                Image(systemName: "archivebox")
                    .foregroundStyle(.secondary)
                Text("Archived")
                Spacer()
                Text("\(garage.archivedVehicles.count)")
                    .foregroundStyle(.secondary)
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.tertiary)
            }
            .padding(.horizontal, 18)
            .frame(minHeight: 52)
            .background(Theme.card, in: RoundedRectangle(cornerRadius: Theme.Radius.group))
        }
        .buttonStyle(.plain)
        .padding(.horizontal, Theme.Spacing.screenEdge)
        .padding(.top, 6)
    }

    /// Grey placeholder cards shown while the garage loads for the first time (mockup 13a).
    private var loadingList: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.betweenCards) {
                ForEach(0..<4, id: \.self) { _ in
                    VehicleCard(vehicle: .sample())
                }
            }
            .padding(Theme.Spacing.screenEdge)
            .redacted(reason: .placeholder)
        }
        .disabled(true)
        .accessibilityLabel("Loading vehicles")
    }

    @ToolbarContentBuilder
    private var toolbarButtons: some ToolbarContent {
        ToolbarItem(placement: .topBarTrailing) {
            Menu {
                Picker("Sort By", selection: $sortOrder) {
                    ForEach(GarageSortOrder.allCases) { order in
                        Text(order.title).tag(order)
                    }
                }
            } label: {
                Label("Sort", systemImage: "arrow.up.arrow.down")
            }
        }
        ToolbarItem(placement: .topBarTrailing) {
            Button {
                isAddingVehicle = true
            } label: {
                Label("Add Vehicle", systemImage: "plus")
            }
            .buttonStyle(.borderedProminent)
        }
    }

    private func archive(_ vehicle: Vehicle) async {
        do {
            try await garage.setArchived(true, for: vehicle)
            toast = Toast(title: "Archived", subtitle: vehicle.name)
        } catch {
            actionError = ErrorMessages.message(for: error)
        }
    }
}

#Preview("Garage") {
    GarageView()
        .environment(GarageStore.preview)
}

#Preview("Empty") {
    GarageView()
        .environment(GarageStore(loadState: .loaded))
}

#Preview("Loading") {
    GarageView()
        .environment(GarageStore(loadState: .loading))
}
