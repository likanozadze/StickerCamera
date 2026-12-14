//
//  Style.swift
//  StickerCamera
//
//  Created by Lika Nozadze on 14/12/2026.
//

import SwiftUI

extension Color {
    /// Makes a colour from a hex code, like the ones in Sketch: Color(0xDB8583)
    init(_ hex: UInt) {
        self.init(red: Double(hex >> 16 & 0xFF) / 255,
                  green: Double(hex >> 8 & 0xFF) / 255,
                  blue: Double(hex & 0xFF) / 255)
    }

    static let numbers = Color(0xF4F1F2)
}

extension LinearGradient {
    /// A gradient from top to bottom.
    init(_ stops: [Gradient.Stop]) {
        self.init(stops: stops, startPoint: .top, endPoint: .bottom)
    }

    static let cameraBody = LinearGradient([
        .init(color: Color(0xFFA096), location: 0),
        .init(color: Color(0xE08A86), location: 0.05),
        .init(color: Color(0xDB8583), location: 0.5),
        .init(color: Color(0xD88282), location: 0.94),
        .init(color: Color(0xA05468), location: 1)
    ])
}

extension View {
    /// Makes a control look set into the camera body: a dark rim with a light lower edge.
    func recessed(in shape: some Shape, rim: CGFloat) -> some View {
        padding(rim)
            .background(LinearGradient(colors: [Color(0x8A3F57), Color(0xB5626F)],
                                       startPoint: .top, endPoint: .bottom), in: shape)
            .background(shape.fill(Color(0xFFAEA4)).offset(y: 3))
    }
}
