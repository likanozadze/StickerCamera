//
//  PhotoImage.swift
//  StickerCamera
//
//  Created by Lika Nozadze on 14/12/2026.
//

import Photos
import SwiftUI

/// Shows one photo from the library, at about the size it needs.
struct PhotoImage: View {
    let photo: PHAsset
    let maxSize: CGFloat
    @State private var image: UIImage?

    var body: some View {
        ZStack {
            if let image {
                Image(uiImage: image).resizable()
            } else {
                Color.clear
            }
        }
        .task(id: photo.localIdentifier) {
            for await image in images() { self.image = image }
        }
    }

    /// iOS often sends a blurry version first, then the sharp one.
    private func images() -> AsyncStream<UIImage> {
        AsyncStream { stream in
            let options = PHImageRequestOptions()
            options.isNetworkAccessAllowed = true // Some photos may only be in iCloud.
            let request = PHImageManager.default().requestImage(
                for: photo,
                targetSize: CGSize(width: maxSize, height: maxSize),
                contentMode: .aspectFit,
                options: options
            ) { image, info in
                if let image { stream.yield(image) }
                if info?[PHImageResultIsDegradedKey] as? Bool != true { stream.finish() }
            }
            stream.onTermination = { _ in PHImageManager.default().cancelImageRequest(request) }
        }
    }
}
