//
//  BottomBar.swift
//  StickerCamera
//
//  Created by Lika Nozadze on 14/12/2026.
//

import SwiftUI

/// A black screen with a big round button at the bottom left that closes it.
struct BottomBar: ViewModifier {
    let icon: String
    let label: String
    let title: String?
    @Environment(\.dismiss) private var dismiss

    func body(content: Content) -> some View {
        content
            .safeAreaInset(edge: .bottom, spacing: 0) {
                ZStack {
                    if let title {
                        Text(title).font(.title3.weight(.heavy))
                    }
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
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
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
    func bottomBar(icon: String, label: String, title: String?) -> some View {
        modifier(BottomBar(icon: icon, label: label, title: title))
    }
}
