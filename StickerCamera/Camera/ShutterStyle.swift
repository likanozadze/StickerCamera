//
//  ShutterStyle.swift
//  StickerCamera
//
//  Created by Lika Nozadze on 14/12/2026.
//

import SwiftUI

/// The big blue shutter. It sinks while you press it.
struct ShutterStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        let pressed = configuration.isPressed

        ZStack {
            Circle()
                .fill(LinearGradient([
                    .init(color: Color(0x2C66C8), location: 0),
                    .init(color: Color(0x1B4A9C), location: 0.07),
                    .init(color: Color(0x163C82), location: 0.5),
                    .init(color: Color(0x1A4796), location: 1)
                ]))
            Circle()
                .fill(LinearGradient(colors: [Color(0x14377A), Color(0x1A468F)],
                                     startPoint: .top, endPoint: .bottom))
                .padding(5)
            configuration.label
        }
        .offset(y: pressed ? 4 : 0)
        .background {
            Circle()
                .fill(Color(0x081A3D))
                .offset(y: 4)
                .shadow(color: Color(0x6B2A45).opacity(0.6), radius: pressed ? 2 : 6, y: pressed ? 3 : 11)
        }
        .frame(width: 150, height: 150)
        .recessed(in: .circle, rim: 5)
        .animation(.easeOut(duration: 0.1), value: pressed)
    }
}
