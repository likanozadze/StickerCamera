//
//  StickersView.swift
//  StickerCamera
//
//  Created by Lika Nozadze on 14/12/2026.
//

import SwiftUI


struct StickersView: View {
    @State private var stickers: [Sticker] = []
    @State private var selected: Sticker.ID?

    private let columns = [GridItem(spacing: 16), GridItem()]

    var body: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 16) {
                ForEach(stickers) { sticker in
                    tile(sticker)
                }
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 16)
        }
        .scrollIndicators(.hidden)
        .overlay {
            if stickers.isEmpty {
                ContentUnavailableView("No stickers yet", systemImage: "pawprint",
                                       description: Text("Take a photo of a dog to make one."))
            }
        }
        .safeAreaInset(edge: .bottom) { shareButton }
        .onAppear { stickers = StickerLibrary.load() }
    }

    private func tile(_ sticker: Sticker) -> some View {
        let isSelected = sticker.id == selected

        return Button {
            selected = isSelected ? nil : sticker.id
        } label: {
            Color(isSelected ? 0xEC9293 : 0x2A282E)
                .aspectRatio(1, contentMode: .fit)
                .overlay {
                    Image(uiImage: sticker.image)
                        .resizable()
                        .scaledToFit()
                        .padding(20)
                }
                .clipShape(.rect(cornerRadius: 20))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Sticker")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    @ViewBuilder
    private var shareButton: some View {
        if let sticker = stickers.first(where: { $0.id == selected }) {
                    let image = Image(uiImage: sticker.image)
                    ShareLink(item: image,
                              preview: SharePreview("Sticker", image: image)) {
                        Text("Share sticker")
                    
                    }
            .buttonStyle(ChunkyButtonStyle.yellow)
            .padding(.horizontal, 31)
            .padding(.top, 12)
        }
    }
}
