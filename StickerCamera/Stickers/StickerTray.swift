//
//  StickerTray.swift
//  StickerCamera
//
//  Created by Lika Nozadze on 18/12/2026.
//

import SwiftUI

struct StickerTray: View {
    var stickers: [Sticker] = []

    var body: some View {
        HStack(spacing: 10) {
            ForEach(stickers.prefix(3)) { sticker in
                Image(uiImage: sticker.image)
                    .resizable()
                    .scaledToFit()
                    .padding(4)
                    .frame(width: 48, height: 48)
                    .background(.stickerTile, in: .rect(cornerRadius: 10))
            
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(.title3.weight(.semibold))
                .foregroundStyle(.white)
        }
        .padding(10)
        .padding(.trailing, 8)
        .background(.stickerTray, in: .rect(cornerRadius: 16))
    }
}

#Preview {
    StickerTray()
        .padding()
}
