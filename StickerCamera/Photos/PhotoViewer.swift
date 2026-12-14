//
//  PhotoViewer.swift
//  StickerCamera
//
//  Created by Lika Nozadze on 14/12/2026.
//

import Photos
import SwiftUI

/// One photo, full screen. Swipe sideways for the others.
struct PhotoViewer: View {
    let photos: [PHAsset]
    @State private var current: String?

    init(photos: [PHAsset], start: PHAsset) {
        self.photos = photos
        _current = State(initialValue: start.localIdentifier)
    }

    var body: some View {
        ScrollView(.horizontal) {
            LazyHStack(spacing: 0) {
                ForEach(photos, id: \.localIdentifier) { photo in
                    PhotoImage(photo: photo, maxSize: 2400)
                        .scaledToFit()
                        .containerRelativeFrame([.horizontal, .vertical])
                        .accessibilityLabel("Photo")
                }
            }
            .scrollTargetLayout()
        }
        .scrollPosition(id: $current)
        .scrollTargetBehavior(.paging)
        .scrollIndicators(.hidden)
        .bottomBar(icon: "chevron.left", label: "Back", title: nil)
    }
}
