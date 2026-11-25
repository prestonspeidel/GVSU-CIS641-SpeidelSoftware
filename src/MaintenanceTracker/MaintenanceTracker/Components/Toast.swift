//
//  Toast.swift
//  MaintenanceTracker
//
//  The small confirmation bubble at the bottom of the screen ("Service logged"),
//  mockup 13c. It hides itself after 4 seconds and can offer an Undo button.
//
//  Usage: .toast($toast), then set toast = Toast(title: "Vehicle added").
//

import SwiftUI

struct Toast: Equatable {
    var title: String
    var subtitle: String?
    /// When set, the toast shows an Undo button that runs this.
    var undo: (() -> Void)?

    /// Each toast is new, so showing the same text twice still restarts the timer.
    private let id = UUID()

    init(title: String, subtitle: String? = nil, undo: (() -> Void)? = nil) {
        self.title = title
        self.subtitle = subtitle
        self.undo = undo
    }

    static func == (first: Toast, second: Toast) -> Bool {
        first.id == second.id
    }
}

struct ToastView: View {
    let toast: Toast
    let onUndo: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "checkmark.circle.fill")
                .font(.title2)
                .foregroundStyle(Theme.green)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 2) {
                Text(toast.title)
                    .font(.subheadline.weight(.semibold))
                if let subtitle = toast.subtitle {
                    Text(subtitle)
                        .font(.footnote)
                        .foregroundStyle(Theme.secondaryText)
                }
            }

            if toast.undo != nil {
                Button("Undo", action: onUndo)
                    .font(.subheadline.weight(.semibold))
                    .padding(.leading, 8)
            }
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 12)
        .background(.regularMaterial, in: Capsule())
        .shadow(color: .black.opacity(0.12), radius: 14, y: 6)
        .accessibilityElement(children: .contain)
    }
}

extension View {
    func toast(_ toast: Binding<Toast?>) -> some View {
        overlay(alignment: .bottom) {
            if let current = toast.wrappedValue {
                ToastView(toast: current) {
                    current.undo?()
                    toast.wrappedValue = nil
                }
                .padding(.bottom, 24)
                .transition(.move(edge: .bottom).combined(with: .opacity))
                .task(id: current) {
                    try? await Task.sleep(for: .seconds(4))
                    if toast.wrappedValue == current {
                        toast.wrappedValue = nil
                    }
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
        .toast(.constant(Toast(title: "Service logged", subtitle: "Oil Change · Daily Driver", undo: {})))
}
