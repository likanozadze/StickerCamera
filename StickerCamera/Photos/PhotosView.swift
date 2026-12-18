//
//  PhotosView.swift
//  StickerCamera
//
//  Created by Lika Nozadze on 14/12/2026.
//

import Photos
import SwiftUI
import TipKit


struct PhotosView: View {
    let library: PhotoLibrary
    @Namespace private var animation
    @State private var photoToDelete: Photo?
    private let deleteTip = DeletePhotoTip()

    private let gap: CGFloat = 8

    var body: some View {
        GeometryReader { screen in
            ScrollView {
                LazyVStack(alignment: .leading, spacing: gap) {
                    ForEach(library.rows) { row in
                        rowView(row, width: screen.size.width)
                    }
                }
            }
            .defaultScrollAnchor(.bottom)
            .scrollIndicators(.hidden)
        }
        .safeAreaInset(edge: .top) {
            if !library.photos.isEmpty {
                TipView(deleteTip).padding(.horizontal, 24).padding(.top, 8)
            }
        }
        .overlay { emptyMessage }
        .confirmationDialog("Delete this photo?", isPresented: Binding(get: { photoToDelete != nil }, set: { if !$0 { photoToDelete = nil } }), titleVisibility: .visible, presenting: photoToDelete) { photo in
            Button("Delete Photo", role: .destructive) {
                PhotoStore.delete(photo)
                library.load()
                deleteTip.invalidate(reason: .actionPerformed)
            }
        } message: { _ in
            Text("Stickers made from it will stay.")
        }
    }

    private func rowView(_ row: PhotoLibrary.Row, width: CGFloat) -> some View {
            let gaps = gap * CGFloat(row.photos.count - 1)
          
            let height = min((width - gaps) / row.shape, 190)

            return HStack(spacing: gap) {
                ForEach(row.photos) { photo in
                    NavigationLink {
                        PhotoViewer(photos: library.photos, start: photo)
                            .grows(from: photo.id, in: animation)
                    } label: {
                        Color.cardBackground
                            .frame(width: height * photo.shape, height: height)
                            .overlay { PhotoImage(photo: photo, maxSize: 500).scaledToFill() }
                            .clipShape(.rect(cornerRadius: 10))
                            .contentShape(.rect)
                    }
                    .buttonStyle(.plain)
                    .growSource(photo.id, in: animation)
                    .accessibilityLabel("Photo")
                    .contextMenu {
                        Button("Delete", systemImage: "trash", role: .destructive) {
                            photoToDelete = photo
                        }
                    }
                }
            }
        }
    @ViewBuilder
        private var emptyMessage: some View {
            if library.photos.isEmpty {
                ContentUnavailableView("Take your first photo", systemImage: "camera")
            }
        }
}
