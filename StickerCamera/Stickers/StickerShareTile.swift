//
//  StickerShareTile.swift
//  StickerCamera
//
//  Created by Lika Nozadze on 18/12/2026.
//

import SwiftUI

struct StickerShareTile: View {
    let sticker: Sticker
    var style = StickerTileStyle()

    var body: some View {
        let image = Image(uiImage: sticker.image)
        ShareLink(item: image, preview: SharePreview("Sticker", image: image)) {
            Color.clear
                .aspectRatio(1, contentMode: .fit)
                .overlay {
                    image
                        .resizable()
                        .scaledToFit()
                        .padding(12)
                }
        }
        .buttonStyle(style)
        .accessibilityLabel("Sticker")
    }
}
