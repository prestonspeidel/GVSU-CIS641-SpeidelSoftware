//
//  NotificationScheduler.swift
//  MaintenanceTracker
//
//  Hands the notifications from NotificationPlanner to iOS. Notifications are
//  scheduled on each device from the synced data, so no push server is needed.
//

import Foundation
import UserNotifications

/// The notification settings, saved on this device. SettingsView edits them with @AppStorage
/// using the same keys.
enum NotificationSettings {
    static let enabledKey = "notificationsEnabled"
    static let daysBeforeKey = "notificationDaysBefore"
    static let defaultDaysBefore = 7

    static var isEnabled: Bool {
        UserDefaults.standard.object(forKey: enabledKey) as? Bool ?? true
    }

    static var daysBefore: Int {
        UserDefaults.standard.object(forKey: daysBeforeKey) as? Int ?? defaultDaysBefore
    }
}

struct NotificationScheduler {
    private var center: UNUserNotificationCenter {
        .current()
    }

    /// Shows the iOS permission prompt, but only if notifications are on in Settings
    /// and the user hasn't answered the prompt yet.
    func requestPermissionIfNeeded() async {
        guard NotificationSettings.isEnabled, await permissionStatus() == .notDetermined else {
            return
        }
        _ = try? await center.requestAuthorization(options: [.alert, .sound, .badge])
    }

    func permissionStatus() async -> UNAuthorizationStatus {
        await center.notificationSettings().authorizationStatus
    }

    /// Replaces every scheduled notification with a fresh plan from the current data.
    /// Runs after loading and after any change to vehicles, records or reminders.
    func sync(vehicles: [Vehicle], records: [MaintenanceRecord], reminders: [MaintenanceReminder]) async {
        center.removeAllPendingNotificationRequests()
        guard await canNotify() else {
            return
        }

        let planned = NotificationPlanner.plan(
            vehicles: vehicles,
            records: records,
            reminders: reminders,
            daysBefore: NotificationSettings.daysBefore
        )
        await add(planned)
    }

    /// Shows notifications right away, e.g. after a new reading makes a reminder due.
    func show(_ alerts: [PlannedNotification]) async {
        guard !alerts.isEmpty, await canNotify() else {
            return
        }
        await add(alerts)
    }

    /// Clears everything, used when signing out.
    func removeAll() {
        center.removeAllPendingNotificationRequests()
        center.removeAllDeliveredNotifications()
    }

    private func canNotify() async -> Bool {
        guard NotificationSettings.isEnabled else {
            return false
        }
        let status = await permissionStatus()
        return status == .authorized || status == .provisional
    }

    private func add(_ notifications: [PlannedNotification]) async {
        for notification in notifications {
            let content = UNMutableNotificationContent()
            content.title = notification.title
            content.body = notification.body
            content.sound = .default
            content.userInfo = ["vehicleID": notification.vehicleID.uuidString]

            var trigger: UNCalendarNotificationTrigger?
            if let fireDate = notification.fireDate {
                let parts = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: fireDate)
                trigger = UNCalendarNotificationTrigger(dateMatching: parts, repeats: false)
            }

            let request = UNNotificationRequest(identifier: notification.id, content: content, trigger: trigger)
            try? await center.add(request)
        }
    }
}
