//
//  MakeStickerButton.swift
//  StickerCamera
//
//  Created by Lika Nozadze on 18/12/2026.
//

import SwiftUI


struct MakeStickerButton: View {
    @Binding var dog: Dog?
    let made: (Sticker) -> Void

    @State private var isWorking = false
    @State private var failed = false

    var body: some View {
        ZStack {
            if let dog {
                Button { makeSticker(from: dog) } label: {
                    Label(title, systemImage: failed ? "exclamationmark.circle.fill" : "pawprint.fill")
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(.textOnYellow)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .background(.buttonYellow, in: .capsule)
                        .shadow(color: .black.opacity(0.25), radius: 6, y: 3)
                }
                .buttonStyle(PillButtonStyle())
                .disabled(isWorking || failed)
                .transition(.scale(scale: 0.8).combined(with: .opacity))
                .task(id: dog.id) {
                    failed = false
                    await hide(dog, after: 5)
                }
            }
        }
        .animation(.spring(duration: 0.3), value: dog?.id)
    }

    private var title: String {
        if failed { return "Couldn't cut out this dog" }
        return isWorking ? "Making sticker…" : "Make sticker"
    }

    private func makeSticker(from dog: Dog) {
        isWorking = true

        DispatchQueue.global(qos: .userInitiated).async {
            let sticker = StickerMaker.makeSticker(from: dog)
            DispatchQueue.main.async {
                isWorking = false
                if let sticker {
                    if self.dog?.id == dog.id { self.dog = nil }
                    made(sticker)
                } else {
                    failed = true
                    Task { await hide(dog, after: 2.5) }
                }
            }
        }
    }

    private func hide(_ shown: Dog, after seconds: Double) async {
        try? await Task.sleep(for: .seconds(seconds))
        guard !Task.isCancelled, !isWorking, dog?.id == shown.id else { return }
        dog = nil
        failed = false
    }
}


private struct PillButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.94 : 1)
            .animation(.easeOut(duration: 0.1), value: configuration.isPressed)
    }
}
