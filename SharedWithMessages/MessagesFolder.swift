//
//  MessagesFolder.swift
//  StickerCamera
//
//  Created by Lika Nozadze on 14/12/2026.
//

import Foundation

/// A folder that both the app and its Messages extension can open.
/// The app puts stickers in, and the extension shows them.
enum MessagesFolder {
    static let url = FileManager.default
        .containerURL(forSecurityApplicationGroupIdentifier: "group.com.likanozadze.stickercamera")?
        .appending(path: "Stickers")

    /// All the stickers in the folder, newest first.
    static func files() -> [URL] {
        guard let url else { return [] }
        let files = (try? FileManager.default.contentsOfDirectory(at: url, includingPropertiesForKeys: [.creationDateKey])) ?? []

        func date(_ file: URL) -> Date {
            (try? file.resourceValues(forKeys: [.creationDateKey]).creationDate) ?? .distantPast
        }
        return files.sorted { date($0) > date($1) }
    }
}
