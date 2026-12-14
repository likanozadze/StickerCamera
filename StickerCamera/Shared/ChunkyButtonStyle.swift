//
//  ChunkyButtonStyle.swift
//  StickerCamera
//
//  Created by Lika Nozadze on 14/12/2026.
//

import SwiftUI

/// A chunky button. It sinks while you press it, like the shutter.
struct ChunkyButtonStyle: ButtonStyle {
    let face: Color
    let edge: Color
    let text: Color

    static let yellow = ChunkyButtonStyle(face: Color(0xFFC93C), edge: Color(0xC98A10), text: Color(0x17161A))
    static let gray = ChunkyButtonStyle(face: Color(0x3B3841), edge: Color(0x0F0E11), text: .white)

    func makeBody(configuration: Configuration) -> some View {
        let shape = RoundedRectangle(cornerRadius: 20)

        configuration.label
            .font(.headline)
            .foregroundStyle(text)
            .frame(maxWidth: .infinity, minHeight: 64)
            .background(face, in: shape)
            .offset(y: configuration.isPressed ? 6 : 0)
            .background { shape.fill(edge).offset(y: 8) }
            .padding(.bottom, 8)
            .animation(.easeOut(duration: 0.1), value: configuration.isPressed)
    }
}
