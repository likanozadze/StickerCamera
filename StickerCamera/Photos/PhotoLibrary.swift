//
//  PhotoLibrary.swift
//  StickerCamera
//
//  Created by Lika Nozadze on 14/12/2026.
//

import Photos
import SwiftUI


@Observable
class PhotoLibrary: NSObject, PHPhotoLibraryChangeObserver {
  
    struct Row: Identifiable {
        let photos: [PHAsset]
        var id: String { photos[0].localIdentifier }

        var shape: CGFloat { photos.reduce(0) { $0 + $1.shape } }
    }

    private(set) var photos: [PHAsset] = []
    private(set) var rows: [Row] = []
    private(set) var isDenied = false


    @MainActor
    func start() async {
        let status = await PHPhotoLibrary.requestAuthorization(for: .readWrite)
        isDenied = status == .denied || status == .restricted
        print("🖼️ Photos:", isDenied ? "❌ denied" : "✅ allowed")

        guard !isDenied else { return }
        PHPhotoLibrary.shared().register(self)
        load()
    }


    func photoLibraryDidChange(_ change: PHChange) {
        load()
    }

    private func load() {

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

    var shape: CGFloat {
        guard pixelHeight > 0 else { return 1 }
        return min(max(CGFloat(pixelWidth) / CGFloat(pixelHeight), 0.45), 2)
    }
}
