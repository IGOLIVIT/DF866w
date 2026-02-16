//
//  CardSurface.swift
//  DF866w
//

import SwiftUI

struct CardSurface<Content: View>: View {
    var cornerRadius: CGFloat = Theme.Radius.medium
    var padding: CGFloat = Theme.Spacing.md
    @ViewBuilder let content: () -> Content

    var body: some View {
        content()
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(Theme.Colors.cardSurface)
                    .shadow(color: .black.opacity(0.06), radius: 8, x: 0, y: 2)
            )
    }
}

#Preview {
    CardSurface {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Text("Title").font(Theme.Typography.headline)
            Text("Subtitle").font(Theme.Typography.subheadline).foregroundColor(Theme.Colors.secondaryText)
        }
    }
    .padding()
}
