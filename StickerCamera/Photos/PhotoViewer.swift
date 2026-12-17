//
//  PhotoViewer.swift
//  StickerCamera
//
//  Created by Lika Nozadze on 14/12/2026.
//

import SwiftUI


struct PhotoViewer: View {
    let photos: [Photo]
    @State private var current: String?

    init(photos: [Photo], start: Photo) {
        self.photos = photos
        _current = State(initialValue: start.id)
    }

    var body: some View {
        ScrollView(.horizontal) {
            LazyHStack(spacing: 0) {
                ForEach(photos) { photo in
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
        .bottomBar(icon: "chevron.left", label: "Back")
    }
}
