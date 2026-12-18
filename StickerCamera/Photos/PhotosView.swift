//
//  PhotosView.swift
//  StickerCamera
//
//  Created by Lika Nozadze on 14/12/2026.
//

import Photos
import SwiftUI


struct PhotosView: View {
    let library: PhotoLibrary
    @Namespace private var animation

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
        .overlay { emptyMessage }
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
