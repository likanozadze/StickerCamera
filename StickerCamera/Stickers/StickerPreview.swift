//
//  StickerPreview.swift
//  StickerCamera
//
//  Created by Lika Nozadze on 14/12/2026.
//

import SwiftUI

/// Shows the new sticker, so you can save it or throw it away.
struct StickerPreview: View {
    let sticker: Sticker
    /// Closes the preview and goes back to the camera.
    let close: () -> Void
    @State private var couldNotSave = false

    var body: some View {
        VStack(spacing: 24) {
            Text("Your sticker")
                .font(.title3.weight(.semibold))
                .foregroundStyle(.white)

            Image(uiImage: sticker.image)
                .resizable()
                .scaledToFit()
                .shadow(color: .black.opacity(0.2), radius: 6, y: 4)
                .padding(32)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color(0xEC9293), in: .rect(cornerRadius: 24))
                .background(Color(0xC9656B), in: .rect(cornerRadius: 24).offset(y: 8))
                .accessibilityLabel("Your sticker")

            VStack(spacing: 12) {
                Button("Save") { save() }
                    .buttonStyle(ChunkyButtonStyle.yellow)
                Button("Discard") { close() }
                    .buttonStyle(ChunkyButtonStyle.gray)
            }
        }
        .padding(.horizontal, 31)
        .padding(.vertical, 16)
        .background { Color(0x222026).ignoresSafeArea() }
        .preferredColorScheme(.dark)
        .alert("Couldn't save the sticker", isPresented: $couldNotSave) {}
    }

    private func save() {
        do {
            try StickerLibrary.save(sticker)
            close()
        } catch {
            couldNotSave = true
        }
    }
}
