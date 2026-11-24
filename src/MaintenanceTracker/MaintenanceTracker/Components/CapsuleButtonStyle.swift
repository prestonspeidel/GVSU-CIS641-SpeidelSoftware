//
//  CapsuleButtonStyle.swift
//  MaintenanceTracker
//
//  The full-width rounded buttons from the mockups.
//  Primary is filled with the accent color; secondary uses the light accent tint.
//

import SwiftUI

struct CapsuleButtonStyle: ButtonStyle {
    var isPrimary = true

    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.body.weight(.semibold))
            .frame(maxWidth: .infinity, minHeight: Theme.primaryButtonHeight)
            .foregroundStyle(isPrimary ? Theme.onAccent : Color.accentColor)
            .background(isPrimary ? Color.accentColor : Theme.accentTint, in: Capsule())
            .opacity(opacity(isPressed: configuration.isPressed))
    }

    private func opacity(isPressed: Bool) -> Double {
        if !isEnabled {
            return 0.45
        }
        return isPressed ? 0.8 : 1
    }
}

#Preview {
    VStack(spacing: 14) {
        Button("Sign In") {}
            .buttonStyle(CapsuleButtonStyle())
        Button("Create Account") {}
            .buttonStyle(CapsuleButtonStyle(isPrimary: false))
        Button("Disabled") {}
            .buttonStyle(CapsuleButtonStyle())
            .disabled(true)
    }
    .padding()
}
