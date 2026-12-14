//
//  PhotosView.swift
//  StickerCamera
//
//  Created by Lika Nozadze on 14/12/2026.
//

import Photos
import SwiftUI

/// Every photo on the iPhone. The newest ones are at the bottom.
struct PhotosView: View {
    let library: PhotoLibrary
    @Namespace private var animation
    @Environment(\.openURL) private var openURL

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
        .bottomBar(icon: "xmark", label: "Close", title: "All photos")
    }

    private func rowView(_ row: PhotoLibrary.Row, width: CGFloat) -> some View {
        let gaps = gap * CGFloat(row.photos.count - 1)
        // Choose the height that makes the row exactly as wide as the screen.
        let height = min((width - gaps) / row.shape, 190)

        return HStack(spacing: gap) {
            ForEach(row.photos, id: \.localIdentifier) { photo in
                NavigationLink {
                    PhotoViewer(photos: library.photos, start: photo)
                        .grows(from: photo.localIdentifier, in: animation)
                } label: {
                    Color(0x222026)
                        .frame(width: height * photo.shape, height: height)
                        .overlay { PhotoImage(photo: photo, maxSize: 500).scaledToFill() }
                        .clipShape(.rect(cornerRadius: 10))
                        .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .growSource(photo.localIdentifier, in: animation)
                .accessibilityLabel("Photo")
            }
        }
    }

    @ViewBuilder
    private var emptyMessage: some View {
        if library.isDenied {
            ContentUnavailableView {
                Label("Allow access to your photos", systemImage: "photo.on.rectangle")
            } description: {
                Text("Turn on Photos for this app in Settings to see your pictures here.")
            } actions: {
                Button("Open Settings") { openURL(URL(string: UIApplication.openSettingsURLString)!) }
            }
        } else if library.photos.isEmpty {
            ContentUnavailableView("Take your first photo", systemImage: "camera")
        }
    }
}
