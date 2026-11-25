//
//  StatusPill.swift
//  MaintenanceTracker
//
//  A small colored label with a dot, e.g. "2 overdue" in red or "All caught up" in green.
//  The text always says the status too, so it never relies on color alone.
//

import SwiftUI

struct StatusPill: View {
    let text: String
    let status: ReminderStatus

    private var colors: (text: Color, background: Color) {
        switch status {
        case .overdue: (Theme.red, Theme.redBackground)
        case .dueSoon: (Theme.orange, Theme.orangeBackground)
        case .upcoming: (Theme.amber, Theme.amberBackground)
        case .later: (Theme.green, Theme.greenBackground)
        case .completed: (Theme.gray, Theme.grayBackground)
        }
    }

    var body: some View {
        HStack(spacing: 6) {
            Circle()
                .frame(width: 7, height: 7)
            Text(text)
                .lineLimit(1)
        }
        .font(.footnote.weight(.semibold))
        .foregroundStyle(colors.text)
        .padding(.horizontal, 10)
        .padding(.vertical, 4)
        .background(colors.background, in: Capsule())
    }
}

#Preview {
    VStack(alignment: .leading, spacing: 8) {
        StatusPill(text: "2 overdue", status: .overdue)
        StatusPill(text: "Oil Change: 286 mi left", status: .dueSoon)
        StatusPill(text: "Winterization: In 9 days", status: .upcoming)
        StatusPill(text: "All caught up", status: .later)
    }
    .padding()
}
