//
//  StickerSheet.swift
//  StickerCamera
//
//  Created by Lika Nozadze on 18/12/2026.
//

import SwiftUI

struct StickerSheet: View {
    let stickers: [Sticker]

    private let columns = [GridItem(), GridItem(), GridItem()]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Stickers")
                    .font(.title3.weight(.semibold))

                LazyVGrid(columns: columns, spacing: 12) {
                    ForEach(stickers) { sticker in
                        Color(0xA5526A)
                            .aspectRatio(1, contentMode: .fit)
                            .overlay {
                                Image(uiImage: sticker.image)
                                    .resizable()
                                    .scaledToFit()
                                    .padding(12)
                            }
                            .clipShape(.rect(cornerRadius: 16))
                    }
                }
            }
            .padding(20)
        }
        .presentationDetents([.medium])
        .presentationDragIndicator(.visible)
        .presentationBackground(Color(0x8A3F57).opacity(0.5))
        .preferredColorScheme(.dark)
    }
}
