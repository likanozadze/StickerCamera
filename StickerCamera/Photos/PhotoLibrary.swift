//
//  PhotoLibrary.swift
//  StickerCamera
//
//  Created by Lika Nozadze on 14/12/2026.
//

import Photos
import SwiftUI


@Observable
class PhotoLibrary {
    
    struct Row: Identifiable {
        let photos: [Photo]
        var id: String { photos[0].id }
        
        var shape: CGFloat { photos.reduce(0) { $0 + $1.shape } }
    }
    
    private(set) var photos: [Photo] = []
    private(set) var rows: [Row] = []
   
    func load() {
        DispatchQueue.global(qos: .userInitiated).async {
            let photos = PhotoStore.load()
            let rows = Self.makeRows(photos)
            DispatchQueue.main.async {
                self.photos = photos
                self.rows = rows
            }
        }
    }
    
    private static func makeRows(_ photos: [Photo]) -> [Row] {
        var rows: [Row] = []
        var current: [Photo] = []
        var width: CGFloat = 0
        for photo in photos.reversed() {
            current.append(photo)
            width += photo.shape
            if width >= 2.6 {
                rows.append(Row(photos: current.reversed()))
                current = []
                width = 0
            }
        }
        if !current.isEmpty { rows.append(Row(photos: current.reversed())) }
        return rows.reversed()
    }
}
