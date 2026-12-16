//
//  StickerMaker.swift
//  StickerCamera
//
//  Created by Lika Nozadze on 14/12/2026.
//

import CoreImage.CIFilterBuiltins
import SwiftUI
import Vision


struct Sticker: Identifiable {
    var id = UUID()
    let image: UIImage
}


enum StickerMaker {

    static func makeSticker(from dog: Dog) -> Sticker? {
        
        let handler = VNImageRequestHandler(cgImage: dog.photo)
        let request = VNGenerateForegroundInstanceMaskRequest()
        try? handler.perform([request])

        guard let result = request.results?.first,
              let subject = subject(in: dog.box, of: result.instanceMask),
              let cutout = try? result.generateMaskedImage(ofInstances: [subject],
                                                           from: handler,
                                                           croppedToInstancesExtent: true)
        else { return nil }
        return addOutline(to: CIImage(cvPixelBuffer: cutout)).map { Sticker(image: $0) }
    }


    private static func subject(in box: CGRect, of mask: CVPixelBuffer) -> Int? {
        CVPixelBufferLockBaseAddress(mask, .readOnly)
        defer { CVPixelBufferUnlockBaseAddress(mask, .readOnly) }
        guard let pixels = CVPixelBufferGetBaseAddress(mask)?.assumingMemoryBound(to: UInt8.self) else { return nil }

        let width = CGFloat(CVPixelBufferGetWidth(mask))
        let height = CGFloat(CVPixelBufferGetHeight(mask))
        let rowLength = CVPixelBufferGetBytesPerRow(mask)

        var counts: [Int: Int] = [:]
        for y in Int((1 - box.maxY) * height)..<Int((1 - box.minY) * height) {
            for x in Int(box.minX * width)..<Int(box.maxX * width) {
                let number = Int(pixels[y * rowLength + x])
                if number > 0 { counts[number, default: 0] += 1 }
            }
        }
        return counts.max { $0.value < $1.value }?.key
    }


    private static func addOutline(to cutout: CIImage) -> UIImage? {
        let grow = CIFilter.morphologyMaximum()
        grow.inputImage = cutout
        grow.radius = Float(max(cutout.extent.width, cutout.extent.height) * 0.025)

        let paintWhite = CIFilter.colorMatrix()
        paintWhite.inputImage = grow.outputImage
        paintWhite.rVector = CIVector(x: 0, y: 0, z: 0, w: 0)
        paintWhite.gVector = CIVector(x: 0, y: 0, z: 0, w: 0)
        paintWhite.bVector = CIVector(x: 0, y: 0, z: 0, w: 0)
        paintWhite.biasVector = CIVector(x: 1, y: 1, z: 1, w: 0)

        guard let outline = paintWhite.outputImage,
              let image = CIContext().createCGImage(cutout.composited(over: outline), from: outline.extent)
        else { return nil }
        return UIImage(cgImage: image)
    }
}
