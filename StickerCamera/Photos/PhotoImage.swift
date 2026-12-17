//
//  PhotoImage.swift
//  StickerCamera
//
//  Created by Lika Nozadze on 14/12/2026.
//

import SwiftUI


struct PhotoImage: View {
    let photo: Photo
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
        .task(id: photo.id) {
                    let url = photo.url
                    let size = maxSize
                    DispatchQueue.global(qos: .userInitiated).async {
                        let small = PhotoStore.thumbnail(of: url, maxSize: size)
                        DispatchQueue.main.async {
                            if let small { image = UIImage(cgImage: small) }
                        }
                    }
                }
            }
        
}
