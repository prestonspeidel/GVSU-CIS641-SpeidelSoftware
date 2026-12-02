//
//  DataExporter.swift
//  MaintenanceTracker
//
//  Builds CSV files of the user's data for Export All Data in Settings, and a single
//  vehicle's history for Export History. The files open in Numbers, Excel and Google Sheets.
//
//  Format: a header row, ISO dates (2026-06-12), plain numbers without commas or
//  currency signs, and Windows line endings, which every spreadsheet app reads.
//

import Foundation

enum DataExporter {
    // MARK: - CSV text

    /// Puts quotes around a field when it has a comma, quote or line break,
    /// and doubles any quotes inside it. "Said "hi"" becomes "Said ""hi""".
    static func field(_ text: String) -> String {
        let needsQuotes = text.contains { $0 == "," || $0 == "\"" || $0.isNewline }
        guard needsQuotes else {
            return text
        }
        return "\"" + text.replacingOccurrences(of: "\"", with: "\"\"") + "\""
    }

    static func csv(header: [String], rows: [[String]]) -> String {
        ([header] + rows)
            .map { $0.map(field).joined(separator: ",") }
            .joined(separator: "\r\n") + "\r\n"
    }

    /// 85214 instead of 85214.0, and 85214.5 when there's a decimal.
    static func number(_ value: Double?) -> String {
        guard let value else {
            return ""
        }
        return value.rounded() == value ? String(Int(value)) : String(value)
    }

    static func money(_ value: Decimal?) -> String {
        value.map { "\($0)" } ?? ""
    }

    static func timestamp(_ date: Date?) -> String {
        date.map { $0.formatted(.iso8601) } ?? ""
    }

    // MARK: - Files

    static func vehiclesCSV(_ vehicles: [Vehicle]) -> String {
        let rows = vehicles.sorted { $0.name < $1.name }.map { vehicle in
            let boatName = vehicle.parentVehicleID.flatMap { id in vehicles.first { $0.id == id }?.name }
            return [
                vehicle.name,
                vehicle.type.displayName,
                vehicle.year.map(String.init) ?? "",
                vehicle.make ?? "",
                vehicle.model ?? "",
                vehicle.identifier ?? "",
                vehicle.usageUnit == .none ? "" : vehicle.usageUnit.name,
                number(vehicle.currentReading),
                timestamp(vehicle.readingUpdatedAt),
                boatName ?? "",
                timestamp(vehicle.archivedAt),
                vehicle.notes ?? "",
                timestamp(vehicle.createdAt),
            ]
        }
        return csv(
            header: ["Name", "Type", "Year", "Make", "Model", "VIN or Hull ID", "Unit", "Current Reading",
                     "Reading Updated", "Trailer For", "Archived", "Notes", "Added"],
            rows: rows
        )
    }

    static func serviceHistoryCSV(_ records: [MaintenanceRecord], vehicles: [Vehicle]) -> String {
        let rows = records.sorted { $0.serviceDate > $1.serviceDate }.map { record in
            let vehicle = vehicles.first { $0.id == record.vehicleID }
            return [
                vehicle?.name ?? "",
                record.serviceDate,
                record.title,
                number(record.reading),
                record.reading == nil ? "" : vehicle?.usageUnit.name ?? "",
                money(record.cost),
                record.notes ?? "",
            ]
        }
        return csv(header: ["Vehicle", "Date", "Service", "Reading", "Unit", "Cost", "Notes"], rows: rows)
    }

    static func remindersCSV(_ reminders: [MaintenanceReminder], vehicles: [Vehicle]) -> String {
        let rows = reminders.sorted { ($0.dueDate ?? "9999") < ($1.dueDate ?? "9999") }.map { reminder in
            let vehicle = vehicles.first { $0.id == reminder.vehicleID }
            return [
                vehicle?.name ?? "",
                reminder.title,
                reminder.dueDate ?? "",
                number(reminder.dueReading),
                reminder.dueReading == nil ? "" : vehicle?.usageUnit.name ?? "",
                reminder.repeatMonths.map(String.init) ?? "",
                number(reminder.repeatReading),
                reminder.isCompleted ? "Completed" : "Open",
                timestamp(reminder.completedAt),
                reminder.notes ?? "",
            ]
        }
        return csv(
            header: ["Vehicle", "Reminder", "Due Date", "Due Reading", "Unit", "Repeat Every (Months)",
                     "Repeat Every (Reading)", "Status", "Completed", "Notes"],
            rows: rows
        )
    }

    // MARK: - Writing

    /// Writes vehicles.csv, service_history.csv and reminders.csv to a temporary
    /// "logbook-export-2026-12-01" folder and returns the three files for the share sheet.
    static func exportAll(vehicles: [Vehicle], records: [MaintenanceRecord], reminders: [MaintenanceReminder]) throws -> [URL] {
        let folder = try newFolder(named: "logbook-export-\(ServiceDate.string(from: .now))")
        return [
            try write(vehiclesCSV(vehicles), to: folder.appending(path: "vehicles.csv")),
            try write(serviceHistoryCSV(records, vehicles: vehicles), to: folder.appending(path: "service_history.csv")),
            try write(remindersCSV(reminders, vehicles: vehicles), to: folder.appending(path: "reminders.csv")),
        ]
    }

    /// One vehicle's service history, e.g. to give to a buyer. Includes a boat's trailer.
    static func exportHistory(of vehicles: [Vehicle], records: [MaintenanceRecord]) throws -> URL {
        let ids = Set(vehicles.map(\.id))
        let name = vehicles.first?.name ?? "Vehicle"
        // Slashes and colons aren't allowed in file names.
        let safeName = name.components(separatedBy: CharacterSet(charactersIn: "/:\\")).joined(separator: "-")
        let folder = try newFolder(named: "logbook-history-\(ServiceDate.string(from: .now))")
        let csv = serviceHistoryCSV(records.filter { ids.contains($0.vehicleID) }, vehicles: vehicles)
        return try write(csv, to: folder.appending(path: "\(safeName) Service History.csv"))
    }

    private static func newFolder(named name: String) throws -> URL {
        let folder = URL.temporaryDirectory.appending(path: name)
        try? FileManager.default.removeItem(at: folder)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        return folder
    }

    private static func write(_ csv: String, to url: URL) throws -> URL {
        // The byte order mark tells Excel the file is UTF-8, so accents and emoji show correctly.
        let data = Data("\u{FEFF}\(csv)".utf8)
        try data.write(to: url, options: .atomic)
        return url
    }
}
