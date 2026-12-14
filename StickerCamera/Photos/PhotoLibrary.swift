//
//  PhotoLibrary.swift
//  StickerCamera
//
//  Created by Lika Nozadze on 14/12/2026.
//

import Photos
import SwiftUI

/// All the photos on the iPhone, oldest first, like Apple's Photos app.
@Observable
class PhotoLibrary: NSObject, PHPhotoLibraryChangeObserver {
    /// A few photos that fill the width of the screen side by side.
    struct Row: Identifiable {
        let photos: [PHAsset]
        var id: String { photos[0].localIdentifier }
        /// How wide the whole row is compared to its height.
        var shape: CGFloat { photos.reduce(0) { $0 + $1.shape } }
    }

    private(set) var photos: [PHAsset] = []
    private(set) var rows: [Row] = []
    private(set) var isDenied = false

    /// Asks for permission, then loads the photos.
    @MainActor
    func start() async {
        let status = await PHPhotoLibrary.requestAuthorization(for: .readWrite)
        isDenied = status == .denied || status == .restricted
        guard !isDenied else { return }
        PHPhotoLibrary.shared().register(self)
        load()
    }

    /// iOS calls this when a photo is added or deleted, in this app or any other.
    func photoLibraryDidChange(_ change: PHChange) {
        load()
    }

    private func load() {
        // Big libraries take a moment, so keep this off the main thread.
        DispatchQueue.global(qos: .userInitiated).async {
            let options = PHFetchOptions()
            options.sortDescriptors = [NSSortDescriptor(key: "creationDate", ascending: true)]
            let result = PHAsset.fetchAssets(with: .image, options: options)
            let photos = result.objects(at: IndexSet(0..<result.count))
            let rows = Self.makeRows(photos)
            DispatchQueue.main.async {
                self.photos = photos
                self.rows = rows
            }
        }
    }

    /// Starts from the newest photo, so the bottom row is always full.
    private static func makeRows(_ photos: [PHAsset]) -> [Row] {
        var rows: [Row] = []
        var current: [PHAsset] = []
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

extension PHAsset {
    /// Width compared to height. Very long photos, like panoramas, are cropped a little.
    var shape: CGFloat {
        guard pixelHeight > 0 else { return 1 }
        return min(max(CGFloat(pixelWidth) / CGFloat(pixelHeight), 0.45), 2)
    }
}
