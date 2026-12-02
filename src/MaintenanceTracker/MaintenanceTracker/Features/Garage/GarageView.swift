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
    @Environment(NotificationRouter.self) private var notificationRouter

    /// The vehicles opened on top of the Garage. Set directly when a notification is tapped.
    @State private var path: [Vehicle.ID] = []

    @State private var filter: GarageFilter = .all
    @State private var searchText = ""
    @AppStorage("garageSortOrder") private var sortOrder: GarageSortOrder = .needsAttention

    @State private var isAddingVehicle = false
    @State private var editingVehicle: Vehicle?
    @State private var loggingVehicle: Vehicle?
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
        var sorter = GarageSorter(filter: filter, searchText: searchText, sortOrder: sortOrder)
        sorter.lastServiceDates = garage.lastServiceDates
        sorter.urgency = garage.urgencyByVehicle
        return sorter.apply(to: garage.activeVehicles)
    }

    var body: some View {
        NavigationStack(path: $path) {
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
        .onChange(of: notificationRouter.vehicleToOpen, initial: true) {
            if let vehicleID = notificationRouter.vehicleToOpen {
                path = [vehicleID]
                notificationRouter.vehicleToOpen = nil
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
        .sheet(item: $loggingVehicle) { vehicle in
            LogServiceView(vehicle: vehicle) { savedToast in
                loggingVehicle = nil
                toast = savedToast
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
                        whenOnline { isAddingVehicle = true }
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
                LoadingGarageList()
            }
        } else {
            vehicleList
        }
    }

    private var vehicleList: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                FilterChips(selection: $filter)

                if garage.isOffline {
                    OfflineBanner {
                        Task { await garage.load() }
                    }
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
                        .foregroundStyle(Theme.secondaryText)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 24)
                }

                if !garage.archivedVehicles.isEmpty {
                    ArchivedRow(count: garage.archivedVehicles.count)
                        .padding(.horizontal, Theme.Spacing.screenEdge)
                        .padding(.top, 6)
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
        .foregroundStyle(Theme.secondaryText)
        .padding(.horizontal, 22)
    }

    private func vehicleLink(for vehicle: Vehicle) -> some View {
        NavigationLink(value: vehicle.id) {
            VehicleCard(vehicle: vehicle, hasTrailer: garage.trailer(for: vehicle) != nil, statusSummary: garage.statusSummary(for: vehicle))
        }
        .buttonStyle(.plain)
        .contextMenu {
            Button("Log Service", systemImage: "wrench.and.screwdriver") {
                whenOnline { loggingVehicle = vehicle }
            }
            Button("Edit", systemImage: "pencil") {
                whenOnline { editingVehicle = vehicle }
            }
            Button("Archive", systemImage: "archivebox") {
                whenOnline { Task { await archive(vehicle) } }
            }
        }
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
                whenOnline { isAddingVehicle = true }
            } label: {
                Label("Add Vehicle", systemImage: "plus")
            }
            .buttonStyle(.borderedProminent)
        }
    }

    /// Changes can't be saved offline, so say so instead of opening a form.
    private func whenOnline(_ action: () -> Void) {
        if garage.isOffline {
            toast = .offline
        } else {
            action()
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
        .environment(NotificationRouter())
}

#Preview("Empty") {
    GarageView()
        .environment(GarageStore(loadState: .loaded))
        .environment(NotificationRouter())
}

#Preview("Loading") {
    GarageView()
        .environment(GarageStore(loadState: .loading))
        .environment(NotificationRouter())
}
