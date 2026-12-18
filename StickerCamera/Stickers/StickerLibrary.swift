//
//  StickerLibrary.swift
//  StickerCamera
//
//  Created by Lika Nozadze on 14/12/2026.
//

import SwiftUI


enum StickerLibrary {
    private static let folder = URL.documentsDirectory.appending(path: "Stickers")


    static func file(for sticker: Sticker) -> URL {
        folder.appending(path: "\(sticker.id).png")
    }

    static func save(_ sticker: Sticker) throws {
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        try sticker.image.pngData()?.write(to: file(for: sticker))
        copyToMessages()
    }

    static func delete(_ sticker: Sticker) {
        try? FileManager.default.removeItem(at: file(for: sticker))
        if let messagesFolder = MessagesFolder.url {
            try? FileManager.default.removeItem(at: messagesFolder.appending(path: "\(sticker.id).png"))
        }
    }

    static func copyToMessages() {
        guard let messagesFolder = MessagesFolder.url else { return }
        DispatchQueue.global(qos: .utility).async {
            try? FileManager.default.createDirectory(at: messagesFolder, withIntermediateDirectories: true)
            for sticker in load().reversed() {
                let copy = messagesFolder.appending(path: "\(sticker.id).png")
                if !FileManager.default.fileExists(atPath: copy.path) {
                    try? smallPNG(of: sticker.image)?.write(to: copy, options: .atomic)
                }
            }
        }
    }


    private static func smallPNG(of image: UIImage) -> Data? {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = false
        format.preferredRange = .standard

        for side in [618.0, 540, 460, 380, 300] {
            let square = CGSize(width: side, height: side)
            let scale = min(side / image.size.width, side / image.size.height)
            let size = CGSize(width: image.size.width * scale, height: image.size.height * scale)
            let origin = CGPoint(x: (side - size.width) / 2, y: (side - size.height) / 2)

            let png = UIGraphicsImageRenderer(size: square, format: format).pngData { _ in
                image.draw(in: CGRect(origin: origin, size: size))
            }
            if png.count <= 500_000 { return png }
        }
        return nil
    }


    static func load() -> [Sticker] {
        let files = (try? FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: [.creationDateKey])) ?? []

        func date(_ file: URL) -> Date {
            (try? file.resourceValues(forKeys: [.creationDateKey]).creationDate) ?? .distantPast
        }
        return files.sorted { date($0) > date($1) }.compactMap { file in
            guard let id = UUID(uuidString: file.deletingPathExtension().lastPathComponent),
                  let image = UIImage(contentsOfFile: file.path) else { return nil }
            return Sticker(id: id, image: image)
        }
    }
}
