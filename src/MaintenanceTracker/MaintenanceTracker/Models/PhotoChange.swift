//
//  PhotoChange.swift
//  MaintenanceTracker
//
//  What the user did with a vehicle's photo on the Add/Edit form.
//

import UIKit

enum PhotoChange {
    case keep
    case replace(UIImage)
    case remove

    var isKeep: Bool {
        if case .keep = self {
            return true
        }
        return false
    }
}
