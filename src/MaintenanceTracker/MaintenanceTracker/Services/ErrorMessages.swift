//
//  ErrorMessages.swift
//  MaintenanceTracker
//
//  Turns errors from saving or loading data into short messages for the user.
//  The full error is printed to the Xcode console to help with debugging.
//

import Foundation

enum ErrorMessages {
    static func message(for error: Error) -> String {
        print("Data error:", error)

        if error is URLError {
            return "Can't connect. Check your connection and try again."
        }
        return "Something went wrong. Try again."
    }
}
