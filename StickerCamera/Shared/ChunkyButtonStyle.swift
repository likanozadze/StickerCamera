//
//  ChunkyButtonStyle.swift
//  StickerCamera
//
//  Created by Lika Nozadze on 14/12/2026.
//

import SwiftUI


struct ChunkyButtonStyle: ButtonStyle {
    let face: Color
    let edge: Color
    let text: Color

    static let yellow = ChunkyButtonStyle(face: .buttonYellow, edge: .buttonYellowEdge, text: .textOnYellow)
    static let gray = ChunkyButtonStyle(face: .grayButton, edge: .grayButtonEdge, text: .white)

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
