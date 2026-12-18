//
//  StickerSheet.swift
//  StickerCamera
//
//  Created by Lika Nozadze on 18/12/2026.
//

import SwiftUI

struct StickerSheet: View {
    let stickers: [Sticker]
    let onDelete: (Sticker) -> Void

    private let columns = [GridItem(), GridItem(), GridItem()]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Stickers")
                    .font(.title3.weight(.semibold))
                
                LazyVGrid(columns: columns, spacing: 12) {
                    ForEach(stickers) { sticker in
                        StickerShareTile(sticker: sticker) { onDelete(sticker) }
                    }
                }
         
            }
            .padding(20)
        }
        .presentationDetents([.medium])
        .presentationDragIndicator(.visible)
        .presentationBackground(Color.stickerTray.opacity(0.5))
        .preferredColorScheme(.dark)
    }
}

struct StickerTileStyle: ButtonStyle {
    var color = Color.stickerTile.opacity(0.5)
    var pressedColor = Color.stickerTile
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .background(configuration.isPressed ? pressedColor : color,
                        in: .rect(cornerRadius: 16))
            .sensoryFeedback(.impact(weight: .light), trigger: configuration.isPressed) { _, pressed in pressed }
    }
}
