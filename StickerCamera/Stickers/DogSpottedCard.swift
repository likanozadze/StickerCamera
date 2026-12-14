//
//  DogSpottedCard.swift
//  StickerCamera
//
//  Created by Lika Nozadze on 14/12/2026.
//

import SwiftUI

/// Slides up after you take a photo of a dog.
struct DogSpottedCard: View {
    let dog: Dog
    @Environment(\.dismiss) private var dismiss
    @State private var sticker: Sticker?
    @State private var isWorking = false
    @State private var message = "Make a sticker?"

    var body: some View {
        VStack(spacing: 24) {
            HStack(spacing: 24) {
                Image(uiImage: dog.picture)
                    .resizable()
                    .scaledToFit()
                    .clipShape(.rect(cornerRadius: 12))
                    .frame(width: 100, height: 92)
                    .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: 8) {
                    Text("Dog spotted!")
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(.white)
                    Text(message)
                        .foregroundStyle(Color(0xC9C5CE))
                }
                Spacer()
            }

            Button(isWorking ? "Making sticker…" : "Make sticker") { makeSticker() }
                .buttonStyle(ChunkyButtonStyle.yellow)
                .disabled(isWorking)

            Button("Just keep photo") { dismiss() }
                .fontWeight(.semibold)
                .foregroundStyle(Color(0xC9C5CE))
        }
        .padding(.horizontal, 31)
        .padding(.top, 16)
        .presentationDetents([.height(320)])
        .presentationDragIndicator(.visible)
        .presentationBackground(Color(0x222026))
        .preferredColorScheme(.dark)
        .fullScreenCover(item: $sticker) { sticker in
            StickerPreview(sticker: sticker) { dismiss() }
        }
    }

    private func makeSticker() {
        isWorking = true
        // Cutting out the dog takes a moment, so keep it off the main thread.
        DispatchQueue.global(qos: .userInitiated).async {
            let sticker = StickerMaker.makeSticker(from: dog)
            DispatchQueue.main.async {
                self.sticker = sticker
                isWorking = false
                if sticker == nil { message = "Couldn't cut out this dog. Try another photo." }
            }
        }
    }
}
