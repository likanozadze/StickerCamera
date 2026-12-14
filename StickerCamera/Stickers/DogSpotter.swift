//
//  DogSpotter.swift
//  StickerCamera
//
//  Created by Lika Nozadze on 14/12/2026.
//

import SwiftUI
import Vision

/// A dog found in a photo.
struct Dog: Identifiable {
    let id = UUID()
    /// The whole photo, and where the dog is in it (from 0 to 1, starting at the bottom left).
    let photo: CGImage
    let box: CGRect
    /// Just the part of the photo with the dog in it.
    let picture: UIImage
}

/// Looks for dogs in a photo with Apple's Vision. It all happens on the iPhone.
enum DogSpotter {
    /// Returns the biggest dog in the photo, or nil if there isn't one.
    static func findDog(in photo: Data) -> Dog? {
        guard let image = smallImage(from: photo) else { return nil }

        let request = VNRecognizeAnimalsRequest()
        try? VNImageRequestHandler(cgImage: image).perform([request])

        let dogs = (request.results ?? []).filter { animal in
            animal.labels.contains { $0.identifier == VNAnimalIdentifier.dog.rawValue && $0.confidence > 0.6 }
        }
        let biggestFirst = dogs.map(\.boundingBox).sorted { $0.width * $0.height > $1.width * $1.height }

        for box in biggestFirst {
            if let picture = image.cropping(to: pixels(box, in: image)), !isOtherAnimal(picture) {
                return Dog(photo: image, box: box, picture: UIImage(cgImage: picture))
            }
        }
        return nil
    }

    /// The animal check only knows cats and dogs, so it can call a lion a dog.
    /// This asks Vision's general check, which knows many more animals, if another one fits better.
    private static func isOtherAnimal(_ picture: CGImage) -> Bool {
        let request = VNClassifyImageRequest()
        try? VNImageRequestHandler(cgImage: picture).perform([request])
        let results = request.results ?? []

        func score(_ name: String) -> Float {
            results.first { $0.identifier == name }?.confidence ?? 0
        }
        // "feline" covers cats, lions and tigers. "ungulates" are animals with hooves, like horses.
        let others = ["feline", "ungulates", "bear", "fox", "coyote_wolf"]
        // Below 0.1 Vision is only guessing, so ignore it.
        return others.contains { score($0) > 0.1 && score($0) > score("dog") }
    }

    /// Vision measures from 0 to 1, starting at the bottom left. Images use pixels, starting at the top left.
    private static func pixels(_ box: CGRect, in image: CGImage) -> CGRect {
        let width = CGFloat(image.width)
        let height = CGFloat(image.height)
        return CGRect(x: box.minX * width,
                      y: (1 - box.maxY) * height,
                      width: box.width * width,
                      height: box.height * height)
    }

    /// A smaller copy of the photo, turned the right way up. It's faster to search than the full photo.
    private static func smallImage(from photo: Data) -> CGImage? {
        guard let source = CGImageSourceCreateWithData(photo as CFData, nil) else { return nil }
        return CGImageSourceCreateThumbnailAtIndex(source, 0, [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceThumbnailMaxPixelSize: 1500
        ] as CFDictionary)
    }
}
