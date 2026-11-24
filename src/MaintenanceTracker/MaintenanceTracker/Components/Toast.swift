//
//  Toast.swift
//  MaintenanceTracker
//
//  The small confirmation bubble at the bottom of the screen ("Vehicle added"),
//  mockup 13c. It hides itself after 4 seconds.
//
//  Usage: .toast($toast), then set toast = Toast(title: "Vehicle added").
//

import SwiftUI

struct Toast: Equatable {
    var title: String
    var subtitle: String?
}

struct ToastView: View {
    let toast: Toast

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "checkmark.circle.fill")
                .font(.title2)
                .foregroundStyle(Theme.green)

            VStack(alignment: .leading, spacing: 2) {
                Text(toast.title)
                    .font(.subheadline.weight(.semibold))
                if let subtitle = toast.subtitle {
                    Text(subtitle)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 12)
        .background(.regularMaterial, in: Capsule())
        .shadow(color: .black.opacity(0.12), radius: 14, y: 6)
        .accessibilityElement(children: .combine)
    }
}

extension View {
    func toast(_ toast: Binding<Toast?>) -> some View {
        overlay(alignment: .bottom) {
            if let current = toast.wrappedValue {
                ToastView(toast: current)
                    .padding(.bottom, 24)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .task(id: current) {
                        try? await Task.sleep(for: .seconds(4))
                        toast.wrappedValue = nil
                    }
            }
        }
        .animation(.spring(duration: 0.35), value: toast.wrappedValue)
        .sensoryFeedback(.success, trigger: toast.wrappedValue) { _, newValue in
            newValue != nil
        }
    }
}

#Preview {
    Color.clear
        .toast(.constant(Toast(title: "Vehicle added", subtitle: "Daily Driver")))
}
