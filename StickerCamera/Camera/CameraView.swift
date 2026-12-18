//
//  CameraView.swift
//  StickerCamera
//
//  Created by Lika Nozadze on 14/12/2026.
//

import SwiftUI
import TipKit

struct CameraView: View {
    @State private var camera = Camera()
    @State private var library = PhotoLibrary()
    @State private var stickers: [Sticker] = []
    @State private var showsStickers = false
    @State private var newSticker: Sticker?
    @State private var shots = 0
    @Namespace private var animation
    private let shutterTip = ShutterTip()
    private let trayTip = StickerTrayTip()
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 39) {
                viewfinder
                controls
                if !stickers.isEmpty {
                    Button {
                        showsStickers = true
                        trayTip.invalidate(reason: .actionPerformed)
                    } label: {
                        StickerTray(stickers: stickers)
                    }
                    .buttonStyle(.plain)
                    .popoverTip(trayTip, arrowEdge: .bottom)
                }
            }
            .padding(.horizontal, 31)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background { LinearGradient.cameraBody.ignoresSafeArea() }
            .toolbar(.hidden, for: .navigationBar)
            .onAppear { stickers = StickerLibrary.load() }
        }
        .task {
            StickerLibrary.copyToMessages()
            await camera.start()
            library.load()
            stickers = StickerLibrary.load()
        }
        
        .onChange(of: camera.savedCount) { library.load() }
        .fullScreenCover(item: $newSticker, onDismiss: { stickers = StickerLibrary.load() }) { sticker in
            StickerPreview(sticker: sticker) { newSticker = nil }
        }
        .sheet(isPresented: $showsStickers) {
            StickerSheet(stickers: stickers) { sticker in
                StickerLibrary.delete(sticker)
                stickers = StickerLibrary.load()
                if stickers.isEmpty { showsStickers = false }
            }
        }
        
    }

    
    private var viewfinder: some View {
        CameraPreview(session: camera.session)
            .aspectRatio(3 / 4, contentMode: .fit)
            .background(.black)
            .overlay { GridLines().stroke(.white.opacity(0.45), lineWidth: 1) }
            .overlay {
                if let message = camera.message {
                    Text(message)
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.white)
                        .padding()
                }
            }
            .overlay(alignment: .bottom) {
                MakeStickerButton(dog: $camera.dog) { newSticker = $0 }
                    .padding(.bottom, 14)
            }
            .clipShape(.rect(cornerRadius: 12))
            .recessed(in: .rect(cornerRadius: 13), rim: 1)
    }
    
    private var controls: some View {
        HStack {
            photoButton
            Spacer()
            shutterButton
            Spacer()
            ZoomRoller(levels: camera.zoomLevels) { camera.setZoom($0) }
        }
    }
    
    private var shutterButton: some View {
        Button {
            camera.takePhoto()
            shots += 1
            ShutterTip.tookPhoto = true
        } label: {
            ZStack {
                Capsule().frame(width: 50, height: 4.5)
                Capsule().frame(width: 4.5, height: 50)
            }
            .foregroundStyle(.numbers)
        }
        .buttonStyle(ShutterStyle())
        .accessibilityLabel("Take photo")
        .sensoryFeedback(.impact(weight: .heavy), trigger: shots)
        .popoverTip(shutterTip, arrowEdge: .bottom)
    }
    
    private var photoButton: some View {
        NavigationLink {
            CollectionView(library: library)
                .grows(from: "photos", in: animation)
        } label: {
            Circle()
                .fill(.photoButtonEmpty)
                .frame(width: 63, height: 63)
                .overlay {
                    if let photo = library.photos.last {
                        PhotoImage(photo: photo, maxSize: 250).scaledToFill()
                    }
                }
                .clipShape(.circle)
                .growSource("photos", in: animation)
                .recessed(in: .circle, rim: 4.5)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Photos")
    }
}


struct GridLines: Shape {
    func path(in rect: CGRect) -> Path {
        Path { path in
            for third in [1.0 / 3, 2.0 / 3] {
                path.move(to: CGPoint(x: rect.width * third, y: 0))
                path.addLine(to: CGPoint(x: rect.width * third, y: rect.height))
                path.move(to: CGPoint(x: 0, y: rect.height * third))
                path.addLine(to: CGPoint(x: rect.width, y: rect.height * third))
            }
        }
    }
}

#Preview {
    CameraView()
}
