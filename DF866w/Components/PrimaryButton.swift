//
//  PrimaryButton.swift
//  DF866w
//

import SwiftUI

struct PrimaryButton: View {
    let title: String
    let action: () -> Void
    var style: Style = .filled
    var isEnabled: Bool = true

    enum Style { case filled, secondary }

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(Theme.Typography.headline)
                .foregroundColor(style == .filled ? .white : Theme.Colors.accent)
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .background(
                    RoundedRectangle(cornerRadius: Theme.Radius.small)
                        .fill(style == .filled ? Theme.Colors.accent : Color.clear)
                        .overlay(
                            RoundedRectangle(cornerRadius: Theme.Radius.small)
                                .stroke(Theme.Colors.accent, lineWidth: style == .secondary ? 2 : 0)
                        )
                )
        }
        .buttonStyle(.plain)
        .disabled(!isEnabled)
        .opacity(isEnabled ? 1 : 0.6)
        .accessibilityLabel(title)
        .accessibilityHint("Double tap to activate")
    }
}

#Preview {
    VStack(spacing: Theme.Spacing.md) {
        PrimaryButton(title: "Start Session", action: {})
        PrimaryButton(title: "Secondary", action: {}, style: .secondary)
    }
    .padding()
}
