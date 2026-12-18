//
//  StickersView.swift
//  StickerCamera
//
//  Created by Lika Nozadze on 14/12/2026.
//
import SwiftUI
import TipKit


struct StickersView: View {
    @State private var stickers: [Sticker] = []

    private let deleteTip = DeleteStickerTip()
    private let columns = [GridItem(spacing: 16), GridItem()]

    var body: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 16) {
                ForEach(stickers) { sticker in
                    StickerShareTile(sticker: sticker,
                                     style: StickerTileStyle(color: .stickerTileGray,
                                                             pressedColor: .stickerTile)) {
                        StickerLibrary.delete(sticker)
                        stickers = StickerLibrary.load()
                        deleteTip.invalidate(reason: .actionPerformed)
                    }
                }
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 16)
        }
        .scrollIndicators(.hidden)
        .safeAreaInset(edge: .top) {
            if !stickers.isEmpty {
                TipView(deleteTip).padding(.horizontal, 24).padding(.top, 8)
            }
        }
        .overlay {
            if stickers.isEmpty {
                ContentUnavailableView("No stickers yet", systemImage: "pawprint",
                                       description: Text("Take a photo of a dog to make one."))
            }
        }
        .onAppear { stickers = StickerLibrary.load() }
    }
}
