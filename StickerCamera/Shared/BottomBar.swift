//
//  BottomBar.swift
//  StickerCamera
//
//  Created by Lika Nozadze on 14/12/2026.
//

import SwiftUI

/// A black screen with a big round button at the bottom left that closes it.
struct BottomBar<Extra: View>: ViewModifier {
    let icon: String
    let label: String
    /// Anything else to show in the bar, next to the round button.
    let extra: Extra
    @Environment(\.dismiss) private var dismiss

    func body(content: Content) -> some View {
        content
            .safeAreaInset(edge: .bottom, spacing: 0) {
                HStack(spacing: 16) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: icon)
                            .font(.system(size: 24, weight: .heavy))
                            .frame(width: 62, height: 62)
                            .background(Color(0x1E1E1E), in: .circle)
                            .overlay { Circle().stroke(.white.opacity(0.15)) }
                    }
                    .accessibilityLabel(label)
                    extra
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .foregroundStyle(.white)
                .padding(.horizontal, 31)
                .padding(.vertical, 20)
                .background { Color.black.ignoresSafeArea() }
            }
            .background { Color.black.ignoresSafeArea() }
            .toolbar(.hidden, for: .navigationBar)
            .preferredColorScheme(.dark)
    }
}

extension View {
    func bottomBar(icon: String, label: String, @ViewBuilder extra: () -> some View = { EmptyView() }) -> some View {
        modifier(BottomBar(icon: icon, label: label, extra: extra()))
    }
}
