//
//  PhotoImage.swift
//  StickerCamera
//
//  Created by Lika Nozadze on 14/12/2026.
//

import Photos
import SwiftUI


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


    private func images() -> AsyncStream<UIImage> {
        AsyncStream { stream in
            let options = PHImageRequestOptions()
            options.isNetworkAccessAllowed = true 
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
