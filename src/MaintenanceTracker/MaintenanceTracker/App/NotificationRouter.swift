//
//  NotificationRouter.swift
//  MaintenanceTracker
//
//  Receives notification events from iOS. Shows notifications while the app is open,
//  and remembers which vehicle to open when the user taps one.
//

import Foundation
import Observation
import UserNotifications

@Observable
final class NotificationRouter: NSObject, UNUserNotificationCenterDelegate {
    /// Set when a notification is tapped. The Garage opens this vehicle, then clears it.
    var vehicleToOpen: UUID?

    /// Without this, iOS hides notifications that arrive while the app is on screen.
    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification
    ) async -> UNNotificationPresentationOptions {
        [.banner, .sound]
    }

    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse
    ) async {
        let vehicleID = (response.notification.request.content.userInfo["vehicleID"] as? String).flatMap(UUID.init)
        await MainActor.run {
            vehicleToOpen = vehicleID
        }
    }
}
