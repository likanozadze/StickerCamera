//
//  PhotoStore.swift
//  StickerCamera
//
//  Created by Lika Nozadze on 17/12/2026.
//

import Foundation
import ImageIO

struct Photo: Identifiable {
    let id: String
    let url: URL
    let shape: CGFloat   
}

enum PhotoStore {
    private static let folder = URL.documentsDirectory.appending(path: "Photos")

    static func save(_ data: Data) throws {
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let file = folder.appending(path: "\(UUID()).jpg")
        try data.write(to: file)
        print("💾 Saved in app:", file.lastPathComponent)
    }
    
    static func delete(_ photo: Photo) {
        try? FileManager.default.removeItem(at: photo.url)
    }

    static func thumbnail(of file: URL, maxSize: CGFloat) -> CGImage? {
        guard let source = CGImageSourceCreateWithURL(file as CFURL, nil) else { return nil }
        return CGImageSourceCreateThumbnailAtIndex(source, 0, [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceThumbnailMaxPixelSize: maxSize
        ] as CFDictionary)
    }
    
    static func load() -> [Photo] {
            let files = (try? FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: [.creationDateKey])) ?? []

            func date(_ file: URL) -> Date {
                (try? file.resourceValues(forKeys: [.creationDateKey]).creationDate) ?? .distantPast
            }
            return files.sorted { date($0) < date($1) }.compactMap { file in
                guard let small = thumbnail(of: file, maxSize: 100) else { return nil }
                let shape = CGFloat(small.width) / CGFloat(small.height)
                return Photo(id: file.lastPathComponent, url: file, shape: min(max(shape, 0.45), 2))
            }
        }
    
}
